package com.jparrack.authorize_net_plugin

import net.authorize.acceptsdk.AcceptSDKApiClient
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNull

/*
 * Unit tests of the Kotlin side that need neither a device nor the network.
 *
 * Once the example app has been built, run them with `./gradlew testDebugUnitTest`
 * in the `example/android/` directory.
 */
internal class AuthorizeNetPluginTest {
    @Test
    fun environmentFor_productionSelectsLive() {
        assertEquals(
            AcceptSDKApiClient.Environment.PRODUCTION,
            AuthorizeNetPlugin.environmentFor("production"),
        )
    }

    @Test
    fun environmentFor_anythingElseSelectsSandbox() {
        for (env in listOf("test", "sandbox", "", "PRODUCTION")) {
            assertEquals(AcceptSDKApiClient.Environment.SANDBOX, AuthorizeNetPlugin.environmentFor(env))
        }
    }

    @Test
    fun presentOrNull_dropsMissingAndBlankValues() {
        assertNull(AuthorizeNetPlugin.presentOrNull(null))
        assertNull(AuthorizeNetPlugin.presentOrNull(""))
        assertNull(AuthorizeNetPlugin.presentOrNull("   "))
        assertEquals("900", AuthorizeNetPlugin.presentOrNull("900"))
    }
}
