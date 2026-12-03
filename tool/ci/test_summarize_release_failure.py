"""Regression fixtures for safe release-failure diagnostics; no real secrets."""

import unittest

from summarize_release_failure import can_retry_gradle_configuration, summarize


class ReleaseFailureSummaryTest(unittest.TestCase):
    def test_missing_wrapper_launcher_is_identified_without_private_path(self):
        output = summarize("/private/fixture-secret.sh: line 14: ./gradlew: No such file or directory")
        self.assertIn("Gradle wrapper launcher is missing", output)
        self.assertNotIn("fixture-secret", output)
        self.assertNotIn("/private", output)

    def test_wrapper_download_failure_exposes_type_but_not_private_url(self):
        output = summarize('Exception in thread "main" java.io.FileNotFoundException: '
                           'https://private.invalid/fixture-secret/gradle.zip')
        self.assertIn('Observed exception type: FileNotFoundException', output)
        self.assertNotIn('fixture-secret', output)
        self.assertNotIn('https://', output)

    def test_missing_flutter_local_properties_has_a_safe_summary(self):
        output = summarize('java.io.FileNotFoundException: '
                           '/private/fixture-secret/android/local.properties (No such file or directory)')
        self.assertIn('Android local.properties is missing', output)
        self.assertNotIn('fixture-secret', output)

    def test_jvm_startup_error_does_not_echo_the_rejected_option(self):
        output = summarize('Unable to start the daemon process. '
                           'Unrecognized VM option fixture-secret')
        self.assertIn('The Gradle JVM could not start.', output)
        self.assertNotIn('fixture-secret', output)

    def test_missing_wrapper_jar_is_identified(self):
        output = summarize("Error: Could not find or load main class org.gradle.wrapper.GradleWrapperMain")
        self.assertIn("The Gradle wrapper JAR is missing or invalid.", output)

    def test_heap_dump_option_is_not_an_oom_error(self):
        output = summarize(
            "Starting Gradle with -Xmx8G -XX:+HeapDumpOnOutOfMemoryError\n"
            "java.io.IOException: No space left on device"
        )
        self.assertNotIn("Java reported OutOfMemoryError", output)
        self.assertIn("A tool reported no space left on device.", output)

    def test_actual_java_oom_is_reported_without_private_details(self):
        output = summarize(
            "java.lang.OutOfMemoryError: Java heap space fixture-secret"
        )
        self.assertIn("Java reported OutOfMemoryError.", output)
        self.assertNotIn("fixture-secret", output)

    def test_frontend_invocation_does_not_imply_compiler_crash(self):
        output = summarize(
            "frontend_server.snapshot --aot --tfa --target=flutter "
            "-DAPI_TOKEN=fixture-secret --packages=/private/packages.json\n"
            "Execution failed for task ':app:compileFlutterBuildRelease'."
        )
        self.assertIn("Failed Gradle task: :app:compileFlutterBuildRelease", output)
        self.assertIn("does not establish which build stage failed", output)
        self.assertNotIn("Null check operator", output)
        self.assertNotIn("fixture-secret", output)
        self.assertNotIn("/private", output)

    def test_asset_failure_after_frontend_keeps_stage_and_exception(self):
        output = summarize(
            "frontend_server.snapshot --aot\n"
            "Target aot_android_asset_bundle failed: PathNotFoundException: "
            "Cannot open file, path = '/private/fixture-secret'\n"
            "#0 AndroidAssetBundle.build "
            "(package:flutter_tools/src/build_system/targets/android.dart:90:4)"
        )
        self.assertIn("Failed Flutter target: aot_android_asset_bundle", output)
        self.assertIn("Observed exception type: PathNotFoundException", output)
        self.assertIn("AndroidAssetBundle.build", output)
        self.assertNotIn("fixture-secret", output)

    def test_font_failure_has_safe_reason_and_exit_code(self):
        output = summarize(
            "IconTreeShakerException: It has non-constant instances of IconData "
            "at the following locations: fixture-secret\n"
            "Font subsetting failed with exit code 255."
        )
        self.assertIn("Non-constant IconData prevents icon tree shaking.", output)
        self.assertIn("Font subset exit code: 255", output)
        self.assertNotIn("fixture-secret", output)

    def test_aot_failure_and_gradle_process_exit_are_preserved(self):
        output = summarize(
            "Target android_aot_release_android_arm64 failed: "
            "Exception: AOT snapshotter exited with code -9\n"
            "Process 'command /private/fixture-secret' "
            "finished with non-zero exit value 137"
        )
        self.assertIn("Failed Flutter target: android_aot_release_android_arm64", output)
        self.assertIn("AOT snapshotter exit code: -9", output)
        self.assertIn("Gradle subprocess exit code: 137", output)
        self.assertNotIn("fixture-secret", output)

    def test_original_compiler_failure_remains_visible(self):
        output = summarize(
            "Null check operator used on a null value\n"
            "Target kernel_snapshot_program failed\n"
            "#0 ConstantEvaluator._recordConstructorCoverage "
            "(package:front_end/src/kernel/constant_evaluator.dart:3082:7)\n"
            "lib/example.dart:10:2"
        )
        self.assertIn("Null check operator used on a null value", output)
        self.assertIn("ConstantEvaluator._recordConstructorCoverage", output)
        self.assertIn("Reported source location: lib/example.dart:10:2", output)

    def test_gradle_script_failure_reports_only_known_location_and_label(self):
        output = summarize(
            "Build file '/private/fixture-secret/android/app/build.gradle.kts' line: 77\n"
            "Script compilation errors: Unresolved reference: fixture-secret"
        )
        self.assertIn("Reported Gradle script location: android/app/build.gradle.kts:77", output)
        self.assertIn("Gradle Kotlin script compilation has unresolved references.", output)
        self.assertNotIn("fixture-secret", output)
        self.assertNotIn("/private", output)

    def test_java_compatibility_failure_hides_dependency_and_credentials(self):
        output = summarize(
            "Could not resolve all artifacts for configuration fixture-secret\n"
            "Dependency requires at least JVM runtime version 21. "
            "This build uses a Java 17 JVM. https://private.invalid/?token=fixture-secret"
        )
        self.assertIn("A build dependency requires Java 21.", output)
        self.assertIn("Gradle plugin dependency resolution failed.", output)
        self.assertNotIn("fixture-secret", output)
        self.assertNotIn("https://", output)

    def test_signing_failure_has_a_fixed_message_without_key_values(self):
        output = summarize("Alias name fixture-secret does not exist in the keystore")
        self.assertIn("The signing key alias was not found in the keystore.", output)
        self.assertNotIn("fixture-secret", output)

    def test_gradle_plugin_download_hides_urls_and_versions(self):
        output = summarize(
            "Could not resolve com.android.tools.build:gradle:9.1.0. "
            "PKIX path building failed at https://private.invalid/fixture-secret"
        )
        self.assertIn("Unresolved build plugin: com.android.tools.build:gradle", output)
        self.assertIn("A build dependency download failed TLS certificate validation.", output)
        self.assertNotIn("fixture-secret", output)
        self.assertNotIn("https://", output)

    def test_reported_kotlin_plugin_resolution_failure_is_retried(self):
        self.assertTrue(can_retry_gradle_configuration(
            "Could not resolve all artifacts for configuration ':classpath'.\n"
            "Could not resolve org.jetbrains.kotlin:kotlin-gradle-plugin:2.4.0."
        ))

    def test_incompatible_kotlin_variant_is_not_retried(self):
        self.assertFalse(can_retry_gradle_configuration(
            "Could not resolve all artifacts for configuration ':classpath'.\n"
            "Could not resolve org.jetbrains.kotlin:kotlin-gradle-plugin:2.4.0.\n"
            "No matching variant"
        ))

    def test_repository_http_failure_hides_private_url(self):
        log = ("Could not resolve all artifacts for configuration ':classpath'.\n"
               "Could not GET 'https://private.invalid/fixture-secret'. "
               "Received status code 503 from server: Service Unavailable")
        self.assertTrue(can_retry_gradle_configuration(log))
        output = summarize(log)
        self.assertIn("Build dependency repository returned HTTP 503.", output)
        self.assertNotIn("fixture-secret", output)

    def test_unrelated_configuration_failure_is_not_retried(self):
        self.assertFalse(can_retry_gradle_configuration("Script compilation errors: Unresolved reference"))

    def test_native_compile_failure_uses_allowlisted_task_only(self):
        output = summarize("Execution failed for task ':app:compileReleaseKotlin'. "
                           "Inconsistent JVM-target compatibility detected: fixture-secret")
        self.assertIn("Failed Gradle task: :app:compileReleaseKotlin", output)
        self.assertIn("Java and Kotlin compilation targets do not match.", output)
        self.assertNotIn("fixture-secret", output)

    def test_unrecognized_gradle_exception_body_is_still_private(self):
        output = summarize("* What went wrong:\n> fixture-secret value\n"
                           "Line 71: password=fixture-secret\n* Try:")
        self.assertNotIn("fixture-secret", output)
        self.assertNotIn("password=", output)

    def test_unknown_messages_arguments_and_task_names_are_withheld(self):
        output = summarize(
            "frontend_server.snapshot --aot --dart-defines=Zml4dHVyZS1zZWNyZXQ= "
            "--dart-define API_TOKEN=fixture-secret --unknown=fixture-secret\n"
            "Execution failed for task ':app:fixture-secret'.\n"
            "Target fixture-secret failed\n"
            "ProcessException: https://example.invalid/?token=fixture-secret\n"
            "Error: Authorization: Bearer fixture-secret"
        )
        self.assertIn("Observed exception type: ProcessException", output)
        for private_value in ("fixture-secret", "Zml4dHVyZS1zZWNyZXQ=", "https://"):
            self.assertNotIn(private_value, output)


if __name__ == "__main__":
    unittest.main()
