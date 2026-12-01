extends SceneTree

func _initialize() -> void:
	var config := EditorInterface.get_editor_settings()
	var sdk := OS.get_environment("ANDROID_SDK_ROOT")
	if sdk.is_empty():
		sdk = OS.get_environment("ANDROID_HOME")
	var java := OS.get_environment("JAVA_HOME")
	config.set_setting("export/android/android_sdk_path", sdk)
	config.set_setting("export/android/java_sdk_path", java)
	config.set_setting("export/android/debug_keystore", OS.get_environment("HOME") + "/.android/debug.keystore")
	print("ANDROID CONFIGURADO: ", sdk)
	quit(0)
