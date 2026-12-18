package com.jparrack.authorize_net_plugin

import android.app.Activity
import android.content.Context
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import kotlinx.coroutines.suspendCancellableCoroutine
import net.authorize.acceptsdk.AcceptSDKApiClient
import net.authorize.acceptsdk.datamodel.merchant.ClientKeyBasedMerchantAuthentication
import net.authorize.acceptsdk.datamodel.transaction.CardData
import net.authorize.acceptsdk.datamodel.transaction.TransactionObject
import net.authorize.acceptsdk.datamodel.transaction.TransactionType
import net.authorize.acceptsdk.datamodel.transaction.callbacks.EncryptTransactionCallback
import net.authorize.acceptsdk.datamodel.transaction.response.EncryptTransactionResponse
import net.authorize.acceptsdk.datamodel.transaction.response.ErrorTransactionResponse
import java.util.Collections
import kotlin.coroutines.resume
import kotlin.coroutines.resumeWithException

/** AuthorizeNetPlugin */
class AuthorizeNetPlugin :
    FlutterPlugin,
    ActivityAware,
    AuthorizeNetPluginApi {
    private var applicationContext: Context? = null
    private var activity: Activity? = null

    // Keeps each in-flight callback reachable until the SDK answers it, so this
    // plugin does not depend on how the SDK holds its callback.
    private val pending: MutableSet<EncryptTransactionCallback> =
        Collections.synchronizedSet(mutableSetOf())

    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        applicationContext = flutterPluginBinding.applicationContext
        AuthorizeNetPluginApi.setUp(flutterPluginBinding.binaryMessenger, this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        AuthorizeNetPluginApi.setUp(binding.binaryMessenger, null)
        applicationContext = null
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity
    }

    override fun onDetachedFromActivityForConfigChanges() {
        activity = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activity = binding.activity
    }

    override fun onDetachedFromActivity() {
        activity = null
    }

    override suspend fun authorizeNetToken(request: TokenRequest): String {
        val context =
            activity ?: applicationContext
                ?: throw FlutterError("NO_CONTEXT", "The plugin is not attached to a Flutter engine.")

        val apiClient =
            AcceptSDKApiClient
                .Builder(context, environmentFor(request.env))
                .connectionTimeout(CONNECTION_TIMEOUT_MS)
                .build()

        val cardData =
            CardData
                .Builder(request.cardNumber, request.expirationMonth, request.expirationYear)
                .apply {
                    // Optional in the Accept SDK. Only set when present: the SDK
                    // validates any value it is given and rejects a blank one.
                    presentOrNull(request.cardCvv)?.let { cvvCode(it) }
                    presentOrNull(request.zipCode)?.let { zipCode(it) }
                    presentOrNull(request.cardHolderName)?.let { cardHolderName(it) }
                }.build()

        val transaction =
            TransactionObject
                .createTransactionObject(TransactionType.SDK_TRANSACTION_ENCRYPTION)
                .cardData(cardData)
                .merchantAuthentication(
                    ClientKeyBasedMerchantAuthentication.createMerchantAuthentication(
                        request.apiLoginId,
                        request.clientId,
                    ),
                ).build()

        return suspendCancellableCoroutine { continuation ->
            // One callback per call, so overlapping calls cannot answer each other.
            val callback =
                object : EncryptTransactionCallback {
                    override fun onEncryptionFinished(response: EncryptTransactionResponse) {
                        pending.remove(this)
                        if (continuation.isActive) continuation.resume(response.dataValue)
                    }

                    override fun onErrorReceived(errorResponse: ErrorTransactionResponse) {
                        pending.remove(this)
                        val error = errorResponse.firstErrorMessage
                        if (continuation.isActive) {
                            continuation.resumeWithException(
                                FlutterError(
                                    error?.messageCode ?: UNKNOWN_ERROR_CODE,
                                    error?.messageText ?: "Authorize.Net returned an error without a message.",
                                ),
                            )
                        }
                    }
                }
            pending.add(callback)
            continuation.invokeOnCancellation { pending.remove(callback) }
            apiClient.getTokenWithRequest(transaction, callback)
        }
    }

    internal companion object {
        const val CONNECTION_TIMEOUT_MS = 5000
        const val UNKNOWN_ERROR_CODE = "UNKNOWN"

        /** `production` is the live environment; anything else is the sandbox. */
        fun environmentFor(env: String): AcceptSDKApiClient.Environment =
            if (env == "production") {
                AcceptSDKApiClient.Environment.PRODUCTION
            } else {
                AcceptSDKApiClient.Environment.SANDBOX
            }

        /** Null when the value is missing or blank, so the SDK is not given it. */
        fun presentOrNull(value: String?): String? = value?.takeUnless { it.isBlank() }
    }
}
