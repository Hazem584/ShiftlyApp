"""Print allowlisted build diagnostics, never raw verbose build output."""

import re
import shlex
import sys
from pathlib import Path


KOTLIN_PLUGIN = "org.jetbrains.kotlin:kotlin-gradle-plugin"
TRANSIENT_HTTP_STATUS = re.compile(r"status code (408|429|500|502|503|504)\b", re.I)


def can_retry_gradle_configuration(log):
    if "Could not resolve all artifacts" not in log:
        return False
    if any(
        marker in log for marker in (
            "No matching variant", "PKIX path building failed",
            "Dependency requires at least JVM runtime version",
        )
    ):
        return False
    return (
        f"Could not resolve {KOTLIN_PLUGIN}:" in log
        or TRANSIENT_HTTP_STATUS.search(log) is not None
        or "Read timed out" in log
        or "Connect timed out" in log
    )


def summarize(log):
    lines = log.splitlines()
    output = ["Release build failed. Raw verbose output is private."]
    # Only fixed known messages are emitted, not adjacent source/config text.
    for marker in (
        "Null check operator used on a null value",
        "Target kernel_snapshot_program failed",
        ":app:compileFlutterBuildRelease",
    ):
        if marker in log:
            output.append(marker)

    if re.search(r"(?:^|[\s/])(?:\./)?gradlew(?:\.bat)?: (?:No such file or directory|not found)", log, re.M):
        output.append("Gradle wrapper launcher is missing; prepare it before invoking Gradle directly.")
    if "Could not find or load main class org.gradle.wrapper.GradleWrapperMain" in log:
        output.append("The Gradle wrapper JAR is missing or invalid.")

    # A frontend invocation only proves the compiler was started. Failure can
    # occur afterwards in AOT, assets/fonts, native hooks, or Gradle. Emit fixed
    # labels for observed signatures, never the exception's arbitrary message.
    signatures = {
        "non-constant instances of IconData": "Non-constant IconData prevents icon tree shaking.",
        "Font subsetting failed": "Font subsetting failed.",
        "The font-subset utility is missing": "The font-subset utility is missing.",
        "Unable to find asset": "An asset referenced by the build could not be found.",
        "No file or variants found for asset": "An asset referenced by pubspec could not be found.",
        "Failed to build native assets": "Native asset compilation failed.",
        "Failed to run build hooks": "Native build hooks failed.",
        "Out of memory": "A tool reported out of memory.",
        "No space left on device": "A tool reported no space left on device.",
        "Gradle build daemon disappeared unexpectedly": "The Gradle daemon disappeared unexpectedly.",
        "Release signing requires": "Required release signing environment values are missing.",
        "Release keystore file is missing": "The release keystore file is missing.",
        "keystore password was incorrect": "The keystore password was rejected.",
        "Cannot recover key": "The signing key could not be recovered.",
        "Android resource linking failed": "Android resource linking failed.",
        "Could not resolve all files": "Gradle dependency resolution failed.",
        "Could not resolve all artifacts": "Gradle plugin dependency resolution failed.",
        "Unsupported class file major version": "The active JDK cannot read a build dependency's Java bytecode.",
        "UnsupportedClassVersionError": "A build dependency was compiled for a newer Java runtime.",
        "requires Java 21": "A build dependency requires Java 21.",
        "Dependency requires at least JVM runtime version 21": "A build dependency requires Java 21.",
        "Inconsistent JVM-target compatibility detected": "Java and Kotlin compilation targets do not match.",
        "requires Java 17": "A build dependency requires Java 17.",
        "invalid source release": "The active Java compiler does not support a requested source target.",
        "Unknown Kotlin JVM target": "The configured Kotlin JVM target is unsupported.",
        "Unresolved reference": "Gradle Kotlin script compilation has unresolved references.",
        "Script compilation errors": "A Gradle build script failed to compile.",
        "Namespace not specified": "An Android dependency is missing its namespace.",
        "SDK location not found": "Gradle could not locate the Android SDK.",
        "License for package": "An Android SDK package license was not accepted.",
        "uses-sdk:minSdkVersion": "An Android dependency requires a higher minimum SDK.",
        "password was incorrect": "The signing keystore password was rejected.",
        "does not exist in the keystore": "The signing key alias was not found in the keystore.",
        "PKIX path building failed": "A build dependency download failed TLS certificate validation.",
        "Read timed out": "A build dependency download timed out.",
        "Could not install Gradle distribution": "The Gradle distribution could not be installed.",
        "Could not download Gradle": "The Gradle distribution download failed.",
        "Could not unzip": "The downloaded Gradle distribution could not be extracted.",
        "Verification of Gradle distribution failed": "Gradle distribution checksum verification failed.",
        "Unable to start the daemon process": "The Gradle JVM could not start.",
        "Unrecognized VM option": "The configured Java runtime rejected a JVM option.",
        "Could not create the Java Virtual Machine": "The configured Java virtual machine could not start.",
        "Could not compile initialization script": "A Gradle initialization script failed to compile.",
        "Could not read script": "A required Gradle script could not be read.",
        "local.properties (No such file or directory)": "Android local.properties is missing before Gradle configuration.",
        "flutter.sdk not set in local.properties": "Android local.properties does not specify the Flutter SDK.",
        "No matching variant": "A build dependency has no variant compatible with the requested platform or JDK.",
        "java.lang.NoSuchMethodError": "A Java library called an unavailable method (check build-tool versions).",
        "java.lang.NoClassDefFoundError": "A Java build-tool class could not be loaded.",
        "Could not create task": "Gradle failed while creating its task graph.",
        "A problem occurred configuring project": "Gradle project configuration failed.",
        "A problem occurred evaluating project": "Gradle project evaluation failed.",
        "Could not find method": "A Gradle script called an unavailable DSL method.",
    }
    output.extend(message for signature, message in signatures.items() if signature in log)
    for status in sorted(set(TRANSIENT_HTTP_STATUS.findall(log))):
        output.append("Build dependency repository returned HTTP " + status + ".")
    # Verbose Gradle startup echoes -XX:+HeapDumpOnOutOfMemoryError. That
    # option is configuration, not evidence that an OOM actually occurred.
    if re.search(r"\bOutOfMemoryError\b", log):
        output.append("Java reported OutOfMemoryError.")
    # Only SDK-owned target/task names can cross the private-log boundary.
    targets = (
        "kernel_snapshot_program", "aot_android_asset_bundle", "android_aot_bundle",
        "android_aot_release_android_arm", "android_aot_release_android_arm64",
        "android_aot_release_android_x64", "release_android_application",
        "build_hooks", "link_hooks", "install_code_assets",
    )
    for target in targets:
        if re.search(r"\bTarget " + re.escape(target) + r" failed\b", log):
            message = "Failed Flutter target: " + target
            output.append(message)
    for task in (
        "compileFlutterBuildRelease", "validateSigningRelease", "packageRelease",
        "processReleaseResources", "mergeReleaseResources", "mergeReleaseAssets",
        "minifyReleaseWithR8", "assembleRelease", "checkReleaseAarMetadata",
        "processReleaseMainManifest", "compileReleaseKotlin", "compileReleaseJavaWithJavac",
    ):
        if re.search(r"Execution failed for task ['\"]:app:" + task + r"['\"]", log):
            output.append("Failed Gradle task: :app:" + task)
    for pattern, label in (
        (r"AOT snapshotter exited with code (-?\d{1,3})\b", "AOT snapshotter exit code"),
        (r"Font subsetting failed with exit code (-?\d{1,3})\b", "Font subset exit code"),
        (r"finished with non-zero exit value (-?\d{1,3})\b", "Gradle subprocess exit code"),
    ):
        for code in dict.fromkeys(re.findall(pattern, log)):
            output.append(label + ": " + code)
    # Print only fixed artifact names and numeric versions, never repository URLs.
    for artifact in ("com.android.tools.build:gradle", KOTLIN_PLUGIN):
        if re.search(r"Could not (?:find|resolve) " + re.escape(artifact) + r":", log):
            output.append("Unresolved build plugin: " + artifact)
    # Gradle's script locations use different syntax from Dart compiler locations.
    for script in ("android/settings.gradle.kts", "android/build.gradle.kts", "android/app/build.gradle.kts"):
        normalized = log.replace("\\", "/")
        pattern = re.escape(script) + r"['\"]? (?:line: |line )(\d{1,5})\b"
        for number in dict.fromkeys(re.findall(pattern, normalized)):
            output.append("Reported Gradle script location: " + script + ":" + number)
    exceptions = (
        "PathNotFoundException", "FileSystemException", "ProcessException",
        "FileNotFoundException", "SocketTimeoutException", "UnknownHostException",
        "SSLHandshakeException", "ConnectException", "ZipException",
        "GradleException", "UnknownPluginException", "InvalidPluginException",
        "SettingsScriptException", "ScriptCompilationException",
        "IconTreeShakerException", "ToolExit", "CompilationError", "FormatException",
    )
    for exception in exceptions:
        if re.search(r"\b" + exception + r"\b", log):
            output.append("Observed exception type: " + exception)

    invocations = []
    for line in lines:
        if "frontend_server" not in line or ".snapshot" not in line:
            continue
        # Paths, positional arguments, -D values, encoded defines, and all
        # option values are withheld. Preserve only known compiler switches.
        command = line[line.find("frontend_server"):]
        try:
            tokens = shlex.split(command)
        except ValueError:
            continue
        safe_switches = {
            "--aot", "--tfa", "--no-tfa", "--track-widget-creation",
            "--no-track-widget-creation", "--link-platform", "--no-link-platform",
            "--embed-sources", "--no-embed-sources", "--incremental",
            "--no-incremental", "--target=flutter",
        }
        known_options = {
            "--sdk-root", "--packages", "--output-dill", "--depfile",
            "--initialize-from-dill", "--platform", "--target",
            "--verbosity", "--source", "--native-assets",
            "--enable-experiment", "--dart-define", "--dart-define-from-file",
        }
        redacted = ["<frontend_server.snapshot>"]
        for token in tokens[1:]:
            key = token.split("=", 1)[0]
            if token in safe_switches:
                redacted.append(token)
            elif token.startswith("-D"):
                redacted.append("-D<redacted>")
            elif key in known_options:
                redacted.append(key + "=<redacted>")
            else:
                redacted.append("<redacted>")
        summary = " ".join(redacted)
        if summary not in invocations:
            invocations.append(summary)
    output.extend("Frontend invocation (redacted): " + line for line in invocations[:3])
    if invocations:
        output.append("A frontend invocation does not establish which build stage failed.")
    if not invocations:
        output.append("No frontend invocation found in verbose output.")

    # Extract compiler/tool package frames only; omit file:// paths and app contents.
    frames = re.findall(
        r"#\d+\s+[A-Za-z0-9_.$<> ]+\(package:"
        r"(?:front_end|frontend_server|kernel|vm|flutter_tools)/[A-Za-z0-9_./-]+\.dart:\d+(?::\d+)?\)",
        log,
    )
    output.extend(dict.fromkeys(frames[:110]))
    locations = re.findall(
        r"(?<![A-Za-z0-9_/])lib/[A-Za-z0-9_./-]+\.dart:\d+:\d+", log
    )
    if locations:
        output.extend("Reported source location: " + location for location in sorted(set(locations))[:20])
    else:
        output.append("No app source location reported; the stack alone cannot identify the responsible expression.")
    output.append("Private build log is deleted by workflow cleanup; no log artifact is uploaded.")
    return "\n".join(output)


if __name__ == "__main__":
    log = Path(sys.argv[-1]).read_text(encoding="utf-8", errors="replace")
    if sys.argv[1] == "--retryable":
        sys.exit(0 if can_retry_gradle_configuration(log) else 1)
    print(summarize(log))
