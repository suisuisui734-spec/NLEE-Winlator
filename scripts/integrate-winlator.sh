#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 2 ]]; then
  echo "Usage: $0 <winlator-app-root> <nlee-engine-root>" >&2
  exit 2
fi

APP_ROOT="$(cd "$1" && pwd)"
NLEE_ROOT="$(cd "$2" && pwd)"
APP_MODULE="$APP_ROOT/app"
JAVA_ROOT="$APP_MODULE/src/main/java"
CPP_ROOT="$APP_MODULE/src/main/cpp"

test -f "$APP_MODULE/build.gradle"
test -f "$CPP_ROOT/CMakeLists.txt"
test -f "$NLEE_ROOT/android-bridge/src/main/java/com/winlator/nlee/NleeNativeBridge.java"
test -f "$NLEE_ROOT/android-bridge/src/main/cpp/nlee_jni.cpp"

python3 - "$APP_MODULE" "$NLEE_ROOT" <<'PY'
from pathlib import Path
import shutil
import sys

app = Path(sys.argv[1])
nlee = Path(sys.argv[2])

def read(rel):
    path = app / rel
    if not path.is_file():
        raise SystemExit(f"Required upstream file missing: {path}")
    return path, path.read_text(encoding="utf-8")

def replace_once(rel, old, new):
    path, content = read(rel)
    count = content.count(old)
    if count == 0 and new in content:
        return
    if count != 1:
        raise SystemExit(f"Expected exactly one patch point in {rel}; found {count}")
    path.write_text(content.replace(old, new, 1), encoding="utf-8")

# Copy the audited Java/JNI peer class without changing the NLEE API.
java_dest = app / "src/main/java/com/winlator/nlee/NleeNativeBridge.java"
java_dest.parent.mkdir(parents=True, exist_ok=True)
shutil.copy2(nlee / "android-bridge/src/main/java/com/winlator/nlee/NleeNativeBridge.java", java_dest)
discovery_dest = java_dest.with_name("NleeRuntimeDiscovery.java")
shutil.copy2(nlee / "android-bridge/src/main/java/com/winlator/nlee/NleeRuntimeDiscovery.java", discovery_dest)
verifier_dest = java_dest.with_name("NleeRuntimePackageVerifier.java")
shutil.copy2(nlee / "android-bridge/src/main/java/com/winlator/nlee/NleeRuntimePackageVerifier.java", verifier_dest)
archive_policy_dest = java_dest.with_name("NleeArchivePathPolicy.java")
shutil.copy2(nlee / "android-bridge/src/main/java/com/winlator/nlee/NleeArchivePathPolicy.java", archive_policy_dest)
installer_dest = java_dest.with_name("NleeRuntimeInstaller.java")
shutil.copy2(nlee / "android-bridge/src/main/java/com/winlator/nlee/NleeRuntimeInstaller.java", installer_dest)
transaction_dest = java_dest.with_name("NleeInstallTransaction.java")
shutil.copy2(nlee / "android-bridge/src/main/java/com/winlator/nlee/NleeInstallTransaction.java", transaction_dest)
storage_policy_dest = java_dest.with_name("NleeStorageBudgetPolicy.java")
shutil.copy2(nlee / "android-bridge/src/main/java/com/winlator/nlee/NleeStorageBudgetPolicy.java", storage_policy_dest)
safe_tree_dest = java_dest.with_name("NleeSafeDirectoryTree.java")
shutil.copy2(nlee / "android-bridge/src/main/java/com/winlator/nlee/NleeSafeDirectoryTree.java", safe_tree_dest)
recovery_dest = java_dest.with_name("NleeInstallRecovery.java")
shutil.copy2(nlee / "android-bridge/src/main/java/com/winlator/nlee/NleeInstallRecovery.java", recovery_dest)
profile_dest = java_dest.with_name("NleeContainerRuntimeProfile.java")
shutil.copy2(nlee / "android-bridge/src/main/java/com/winlator/nlee/NleeContainerRuntimeProfile.java", profile_dest)
box64_layout_dest = java_dest.with_name("NleeBox64RuntimeLayout.java")
shutil.copy2(nlee / "android-bridge/src/main/java/com/winlator/nlee/NleeBox64RuntimeLayout.java", box64_layout_dest)
elf_info_dest = java_dest.with_name("NleeElfDynamicInfo.java")
shutil.copy2(nlee / "android-bridge/src/main/java/com/winlator/nlee/NleeElfDynamicInfo.java", elf_info_dest)
symbol_versions_dest = java_dest.with_name("NleeElfSymbolVersions.java")
shutil.copy2(nlee / "android-bridge/src/main/java/com/winlator/nlee/NleeElfSymbolVersions.java", symbol_versions_dest)
dependency_resolver_dest = java_dest.with_name("NleeRuntimeDependencyResolver.java")
shutil.copy2(nlee / "android-bridge/src/main/java/com/winlator/nlee/NleeRuntimeDependencyResolver.java", dependency_resolver_dest)
launch_resolver_dest = java_dest.with_name("NleeRuntimeLaunchResolver.java")
shutil.copy2(nlee / "android-bridge/src/main/java/com/winlator/nlee/NleeRuntimeLaunchResolver.java", launch_resolver_dest)
execution_preflight_dest = java_dest.with_name("NleeRuntimeExecutionPreflight.java")
shutil.copy2(nlee / "android-bridge/src/main/java/com/winlator/nlee/NleeRuntimeExecutionPreflight.java", execution_preflight_dest)
package_dialog_dest = java_dest.with_name("NleeRuntimePackageDialog.java")
shutil.copy2(nlee / "android-bridge/src/main/java/com/winlator/nlee/NleeRuntimePackageDialog.java", package_dialog_dest)
# Guard the Runtime Manager dependency-report integration against stale engine snapshots.
if "Resolve Box64 runtime dependencies" not in package_dialog_dest.read_text(encoding="utf-8"):
    raise SystemExit("NLEE Runtime Manager dependency report action is missing")
if "NleeRuntimeDependencyResolver.inspect" not in package_dialog_dest.read_text(encoding="utf-8"):
    raise SystemExit("NLEE Runtime Manager is not wired to the static dependency resolver")
if "NleeElfSymbolVersions.inspect" not in package_dialog_dest.read_text(encoding="utf-8"):
    raise SystemExit("NLEE Runtime Manager is missing GNU ABI version diagnostics")

# Keep the NLEE source snapshot inside the APK source tree for a reproducible native build.
nlee_dest = app / "src/main/cpp/nlee-engine"
if nlee_dest.exists():
    shutil.rmtree(nlee_dest)
shutil.copytree(nlee, nlee_dest, ignore=shutil.ignore_patterns(".git", "build*", ".deps"))

# Build only the core + JNI library; don't add host test executables to the Android build.
integration_cmake = app / "src/main/cpp/nlee-integration/CMakeLists.txt"
integration_cmake.parent.mkdir(parents=True, exist_ok=True)
integration_cmake.write_text("""set(NLEE_ENGINE_ROOT ${CMAKE_CURRENT_LIST_DIR}/../nlee-engine)

add_library(nlee_core STATIC
    ${NLEE_ENGINE_ROOT}/nlee-core/src/execution_profile.cpp
    ${NLEE_ENGINE_ROOT}/nlee-core/src/box64_controller.cpp
    ${NLEE_ENGINE_ROOT}/nlee-core/src/runtime_catalog.cpp
    ${NLEE_ENGINE_ROOT}/nlee-core/src/runtime_inventory.cpp
    ${NLEE_ENGINE_ROOT}/nlee-core/src/runtime_archive_policy.cpp
)
target_include_directories(nlee_core PUBLIC ${NLEE_ENGINE_ROOT}/nlee-core/include)
target_compile_features(nlee_core PUBLIC cxx_std_17)
set_target_properties(nlee_core PROPERTIES POSITION_INDEPENDENT_CODE ON)
target_compile_options(nlee_core PRIVATE -Wall -Wextra -Wpedantic -Werror)

add_library(nlee_jni SHARED
    ${NLEE_ENGINE_ROOT}/android-bridge/src/main/cpp/nlee_jni.cpp
)
target_include_directories(nlee_jni PRIVATE ${NLEE_ENGINE_ROOT}/nlee-core/include)
target_compile_features(nlee_jni PRIVATE cxx_std_17)
target_compile_options(nlee_jni PRIVATE -Wall -Wextra -Wpedantic -Werror)
target_link_libraries(nlee_jni PRIVATE nlee_core)
""", encoding="utf-8")

cmake_path = app / "src/main/cpp/CMakeLists.txt"
cmake_text = cmake_path.read_text(encoding="utf-8")
if "add_subdirectory(nlee-integration)" not in cmake_text:
    cmake_path.write_text(cmake_text.rstrip() + "\n\n# Optional NLEE ARM64 JNI bridge.\nadd_subdirectory(nlee-integration)\n", encoding="utf-8")

launcher_rel = "src/main/java/com/winlator/xenvironment/components/GuestProgramLauncherComponent.java"
_, launcher = read(launcher_rel)
if "import com.winlator.nlee.NleeNativeBridge;" not in launcher:
    launcher = launcher.replace(
        "import com.winlator.box64.Box64PresetManager;\n",
        "import com.winlator.box64.Box64PresetManager;\nimport com.winlator.box64.Box64Utils;\nimport com.winlator.nlee.NleeNativeBridge;\nimport com.winlator.nlee.NleeRuntimeDiscovery;\n",
        1,
    )
if "import java.util.Map;" not in launcher:
    launcher = launcher.replace("import java.util.List;\n", "import java.util.List;\nimport java.util.Map;\n", 1)
call = "        addBox64EnvVars(envVars);\n"
if "        applyNleeEnvironment(envVars);\n" not in launcher:
    if launcher.count(call) != 1:
        raise SystemExit("Cannot identify unique Box64 environment insertion point")
    launcher = launcher.replace(call, call + "        applyNleeEnvironment(envVars);\n", 1)
method_marker = "    private void addBox64EnvVars(EnvVars envVars) {"
method = """    private void applyNleeEnvironment(EnvVars envVars) {
        Context context = environment.getContext();
        SharedPreferences preferences = PreferenceManager.getDefaultSharedPreferences(context);
        if (!preferences.getBoolean("nlee_enabled", false)) return;

        try {
            Map<String, String> additions = NleeNativeBridge.buildEnvironment(
                Box64Utils.extractBinVersion(context),
                preferences.getInt("nlee_cpu_policy", 0)
            );
            // Null means unsupported Box64 version or unavailable JNI: keep Winlator's preset.
            if (additions != null) {
                for (Map.Entry<String, String> entry : additions.entrySet()) {
                    envVars.put(entry.getKey(), entry.getValue());
                }
            }
        }
        catch (RuntimeException ignored) {
            // Fail open: a policy/bridge error must never prevent the original launch.
        }
    }

"""
if "private void applyNleeEnvironment(" not in launcher:
    if launcher.count(method_marker) != 1:
        raise SystemExit("Cannot identify unique Box64 helper insertion point")
    launcher = launcher.replace(method_marker, method + method_marker, 1)
(app / launcher_rel).write_text(launcher, encoding="utf-8")

# Assert the launch boundary: NLEE policy is applied after Winlator's Box64 preset,
# but before per-container/user overrides and the final process execution.
nlee_call = "        applyNleeEnvironment(envVars);"
box64_call = "        addBox64EnvVars(envVars);"
user_merge = "this.envVars"
process_exec = "ProcessHelper.exec("
if launcher.count(nlee_call) != 1:
    raise SystemExit("Expected exactly one NLEE environment call")
if launcher.count(box64_call) != 1:
    raise SystemExit("Expected exactly one Winlator Box64 preset call")
nlee_pos = launcher.index(nlee_call)
if not (launcher.index(box64_call) < nlee_pos):
    raise SystemExit("NLEE policy must follow the Winlator Box64 preset")
merge_pos = launcher.find(user_merge, nlee_pos)
exec_pos = launcher.find(process_exec, nlee_pos)
if merge_pos < 0 or exec_pos < 0 or not (nlee_pos < merge_pos < exec_pos):
    raise SystemExit("Launch boundary changed: user/container overrides must follow NLEE and precede ProcessHelper.exec")
if "NleeRuntimeLaunchResolver.inspect(" in launcher:
    raise SystemExit("Dry-run runtime resolver must not be wired into live execution yet")

# Keep runtime manager entry points in DEX until the settings UI invokes them.
proguard_path = app / "proguard-rules.pro"
proguard_rules = proguard_path.read_text(encoding="utf-8") if proguard_path.exists() else ""
keep_rules = """
# NLEE runtime package manager APIs.
-keep class com.winlator.nlee.NleeRuntimeInstaller { *; }\n-keep class com.winlator.nlee.NleeInstallTransaction { *; }
-keep class com.winlator.nlee.NleeRuntimePackageVerifier { *; }
-keep class com.winlator.nlee.NleeRuntimePackageDialog { *; }
-keep class com.winlator.nlee.NleeRuntimeLaunchResolver { *; }
-keep class com.winlator.nlee.NleeRuntimeExecutionPreflight { *; }
-keep class com.winlator.nlee.NleeElfDynamicInfo { *; }\n-keep class com.winlator.nlee.NleeElfSymbolVersions { *; }
-keep class com.winlator.nlee.NleeRuntimeDependencyResolver { *; }
-keep class com.winlator.nlee.NleeBox64RuntimeLayout { *; }
"""
if "com.winlator.nlee.NleeRuntimeInstaller" not in proguard_rules:
    proguard_path.write_text(proguard_rules.rstrip() + "\n\n" + keep_rules.lstrip(), encoding="utf-8")


# Add an opt-in toggle and policy selector to Winlator Settings.
layout_rel = "src/main/res/layout/settings_fragment.xml"
_, layout = read(layout_rel)
layout_marker = """                    <View style="@style/FieldSeparator" />

                    <CheckBox
                        android:id="@+id/CBEnableWineDebug""" 
layout_insert = """                    <View style="@style/FieldSeparator" />

                    <TextView
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:text="@string/nlee_engine" />

                    <CheckBox
                        android:id="@+id/CBEnableNlee"
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:text="@string/enable_nlee" />

                    <Spinner
                        style="@style/ComboBox"
                        android:id="@+id/SNleePolicy"
                        android:layout_width="match_parent"
                        android:layout_height="wrap_content" />

                    <TextView
                        android:layout_width="match_parent"
                        android:layout_height="wrap_content"
                        android:text="@string/nlee_box64_compatibility"
                        android:textSize="12sp" />

                    <TextView
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:text="@string/nlee_runtime_inventory_title"
                        android:layout_marginTop="10dp" />

                    <Spinner
                        style="@style/ComboBox"
                        android:id="@+id/SNleeContainer"
                        android:layout_width="match_parent"
                        android:layout_height="wrap_content" />

                    <Button
                        android:id="@+id/BTNleeRefresh"
                        android:layout_width="match_parent"
                        android:layout_height="wrap_content"
                        android:text="@string/nlee_refresh_inventory" />

                    <TextView
                        android:id="@+id/TVNleeRuntimeInventory"
                        android:layout_width="match_parent"
                        android:layout_height="wrap_content"
                        android:text="@string/nlee_inventory_loading"
                        android:textIsSelectable="true"
                        android:textSize="12sp"
                        android:padding="8dp" />

                    <TextView
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:text="Box64 runtime preference for selected container" />
                    <Spinner
                        style="@style/ComboBox"
                        android:id="@+id/SNleeBox64Version"
                        android:layout_width="match_parent"
                        android:layout_height="wrap_content" />
                    <Button
                        android:id="@+id/BTNleeSaveBox64Version"
                        android:layout_width="match_parent"
                        android:layout_height="wrap_content"
                        android:text="Save container runtime preference" />

                    <Button
                        android:id="@+id/BTNleeOpenPackageManager"
                        android:layout_width="match_parent"
                        android:layout_height="wrap_content"
                        android:text="@string/nlee_open_package_manager" />

                    <View style="@style/FieldSeparator" />

                    <CheckBox
                        android:id="@+id/CBEnableWineDebug"""
if "android:id=\"@+id/CBEnableNlee\"" not in layout:
    if layout.count(layout_marker) != 1:
        raise SystemExit("Cannot identify unique Box64 settings insertion point")
    layout = layout.replace(layout_marker, layout_insert, 1)
(app / layout_rel).write_text(layout, encoding="utf-8")

settings_rel = "src/main/java/com/winlator/SettingsFragment.java"
_, settings = read(settings_rel)
if "import com.winlator.nlee.NleeRuntimeDiscovery;" not in settings:
    import_anchor = "import com.winlator.container.ContainerManager;\n"
    if import_anchor not in settings:
        raise SystemExit("Cannot identify ContainerManager import in SettingsFragment")
    settings = settings.replace(import_anchor, import_anchor + "import com.winlator.nlee.NleeRuntimeDiscovery;\nimport com.winlator.nlee.NleeRuntimeInstaller;\nimport com.winlator.nlee.NleeContainerRuntimeProfile;\n", 1)
    if "import com.winlator.nlee.NleeRuntimeInstaller;" not in settings:
        settings = settings.replace("import com.winlator.nlee.NleeRuntimeDiscovery;\n", "import com.winlator.nlee.NleeRuntimeDiscovery;\nimport com.winlator.nlee.NleeRuntimeInstaller;\nimport com.winlator.nlee.NleeContainerRuntimeProfile;\n", 1)
settings_anchor = "        loadBox64PresetSpinner(view, sBox64Preset);\n"
settings_add = """        loadBox64PresetSpinner(view, sBox64Preset);

        final CheckBox cbEnableNlee = view.findViewById(R.id.CBEnableNlee);
        cbEnableNlee.setChecked(preferences.getBoolean("nlee_enabled", false));
        final Spinner sNleePolicy = view.findViewById(R.id.SNleePolicy);
        String[] nleePolicies = {
            getString(R.string.nlee_conservative),
            getString(R.string.nlee_balanced),
            getString(R.string.nlee_performance)
        };
        sNleePolicy.setAdapter(new ArrayAdapter<>(context, android.R.layout.simple_spinner_dropdown_item, nleePolicies));
        int savedNleePolicy = preferences.getInt("nlee_cpu_policy", 0);
        sNleePolicy.setSelection(savedNleePolicy >= 0 && savedNleePolicy < nleePolicies.length ? savedNleePolicy : 0);
        sNleePolicy.setEnabled(cbEnableNlee.isChecked());
        cbEnableNlee.setOnCheckedChangeListener((buttonView, isChecked) -> sNleePolicy.setEnabled(isChecked));

        final Spinner sNleeContainer = view.findViewById(R.id.SNleeContainer);
        final TextView tvNleeInventory = view.findViewById(R.id.TVNleeRuntimeInventory);
        final ArrayList<Container> nleeContainers = new ContainerManager(context).getContainers();
        ArrayList<String> nleeContainerNames = new ArrayList<>();
        for (Container item : nleeContainers) {
            nleeContainerNames.add(item.getName() + " (#" + item.id + ")");
        }
        if (nleeContainerNames.isEmpty()) nleeContainerNames.add(getString(R.string.nlee_no_containers));
        sNleeContainer.setAdapter(new ArrayAdapter<>(context, android.R.layout.simple_spinner_dropdown_item, nleeContainerNames));
        final Spinner sNleeBox64Version = view.findViewById(R.id.SNleeBox64Version);
        Runnable refreshNleeBox64Versions = () -> {
            int selected = sNleeContainer.getSelectedItemPosition();
            ArrayList<String> options = new ArrayList<>();
            options.add("(Use Winlator default)");
            options.addAll(NleeRuntimeInstaller.getInstalledVersions(context, "box64"));
            sNleeBox64Version.setAdapter(new ArrayAdapter<>(context, android.R.layout.simple_spinner_dropdown_item, options));
            if (selected >= 0 && selected < nleeContainers.size()) {
                String requested = nleeContainers.get(selected).getExtra(NleeContainerRuntimeProfile.BOX64_VERSION_KEY);
                NleeContainerRuntimeProfile.Resolution resolution =
                        NleeContainerRuntimeProfile.resolveBox64(requested,
                                NleeRuntimeInstaller.getInstalledVersions(context, "box64"));
                int index = resolution.status == NleeContainerRuntimeProfile.Status.INSTALLED_SELECTION
                        ? options.indexOf(resolution.version) : 0;
                sNleeBox64Version.setSelection(index >= 0 ? index : 0);
            } else sNleeBox64Version.setSelection(0);
        };
        view.findViewById(R.id.BTNleeSaveBox64Version).setOnClickListener(v -> {
            int selected = sNleeContainer.getSelectedItemPosition();
            if (selected < 0 || selected >= nleeContainers.size()) return;
            String choice = String.valueOf(sNleeBox64Version.getSelectedItem());
            nleeContainers.get(selected).putExtra(NleeContainerRuntimeProfile.BOX64_VERSION_KEY,
                    choice.equals("(Use Winlator default)") ? null : choice);
            nleeContainers.get(selected).saveData();
            tvNleeInventory.setText("Preference saved per container. This setting is not yet used to execute a separate Box64 binary; Winlator keeps its original runtime.");
        });
        refreshNleeBox64Versions.run();

        Runnable refreshNleeInventory = () -> {
            int selected = sNleeContainer.getSelectedItemPosition();
            if (selected < 0 || selected >= nleeContainers.size()) {
                tvNleeInventory.setText(R.string.nlee_no_containers);
                return;
            }
            Container selectedContainer = nleeContainers.get(selected);
            StringBuilder report = new StringBuilder();
            report.append(selectedContainer.getName()).append(" (#").append(selectedContainer.id).append(")\\n");
            try {
                for (NleeRuntimeDiscovery.Record record : NleeRuntimeDiscovery.scan(context, selectedContainer)) {
                    report.append("\\n").append(record.componentId.toUpperCase()).append("  [")
                        .append(record.status).append("]  ").append(record.version)
                        .append("\\n").append(record.detail);
                }
            }
            catch (RuntimeException error) {
                report.append("\\n").append(getString(R.string.nlee_inventory_unavailable));
            }
            tvNleeInventory.setText(report.toString());
        };
        sNleeContainer.setOnItemSelectedListener(new android.widget.AdapterView.OnItemSelectedListener() {
            @Override
            public void onItemSelected(android.widget.AdapterView<?> parent, View itemView, int position, long id) {
                refreshNleeInventory.run();
                refreshNleeBox64Versions.run();
            }
            @Override
            public void onNothingSelected(android.widget.AdapterView<?> parent) {}
        });
        view.findViewById(R.id.BTNleeOpenPackageManager).setOnClickListener(v ->
            new com.winlator.nlee.NleeRuntimePackageDialog().show(getParentFragmentManager(), "nlee-runtime-packages"));
        view.findViewById(R.id.BTNleeRefresh).setOnClickListener(v -> refreshNleeInventory.run());
        refreshNleeInventory.run();
"""
if "final CheckBox cbEnableNlee" not in settings:
    if settings.count(settings_anchor) != 1:
        raise SystemExit("Cannot identify unique SettingsFragment Box64 anchor")
    settings = settings.replace(settings_anchor, settings_add, 1)
save_anchor = '            editor.putString("box64_preset", Box64PresetManager.getSpinnerSelectedId(sBox64Preset));\n'
save_add = save_anchor + '            editor.putBoolean("nlee_enabled", cbEnableNlee.isChecked());\n            editor.putInt("nlee_cpu_policy", sNleePolicy.getSelectedItemPosition());\n'
if 'editor.putBoolean("nlee_enabled"' not in settings:
    if settings.count(save_anchor) != 1:
        raise SystemExit("Cannot identify unique settings save anchor")
    settings = settings.replace(save_anchor, save_add, 1)
(app / settings_rel).write_text(settings, encoding="utf-8")

strings_rel = "src/main/res/values/strings.xml"
strings_path, strings = read(strings_rel)
if '<string name="nlee_engine">' not in strings:
    additions = """    <string name="nlee_engine">NLEE Engine</string>
    <string name="enable_nlee">Enable NLEE CPU policy (experimental)</string>
    <string name="nlee_box64_compatibility">NLEE currently applies only to Box64 0.4.4. Other versions keep the original Winlator settings.</string>
    <string name="nlee_conservative">Conservative</string>
    <string name="nlee_balanced">Balanced</string>
    <string name="nlee_performance">Performance</string>
    <string name="nlee_runtime_inventory_title">Runtime inventory (read-only)</string>
    <string name="nlee_refresh_inventory">Refresh runtime inventory</string>
    <string name="nlee_inventory_loading">Scanning installed runtime files...</string>
    <string name="nlee_no_containers">No containers found</string>
    <string name="nlee_inventory_unavailable">Runtime inventory is temporarily unavailable.</string>
    <string name="nlee_open_package_manager">Open runtime package manager</string>
"""
    strings_path.write_text(strings.replace("</resources>", additions + "</resources>", 1), encoding="utf-8")

print("NLEE integration applied: opt-in settings, fail-open Box64 version gate, JNI library, and user override precedence.")
PY
