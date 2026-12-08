select_java_version() {
	local jar="$1" requested="$2" release recommended supported

	case "$requested" in
		auto|17|21|25) ;;
		*) echo "Invalid linux_java_version: $requested" >&2; return 1 ;;
	esac

	if [[ ! "$jar" =~ /sonar-application-([0-9]+)\.([0-9]+)\.[0-9]+\.[0-9]+\.jar$ ]]; then
		echo "Cannot determine the SonarQube release from the application JAR: $jar" >&2
		return 1
	fi
	release="${BASH_REMATCH[1]}.${BASH_REMATCH[2]}"

	case "$release" in
		10.8) recommended=17; supported=" 17 " ;;
		2025.[1-6]) recommended=21; supported=" 17 21 " ;;
		2026.[1-5]) recommended=25; supported=" 21 25 " ;;
		*) recommended=""; supported="" ;;
	esac

	if [[ "$requested" == "auto" ]]; then
		if [[ -z "$recommended" ]]; then
			echo "No automatic Java selection for SonarQube $release; check its requirements and set linux_java_version explicitly." >&2
			return 1
		fi
		echo "$recommended"
	elif [[ -z "$supported" ]]; then
		echo "Warning: Java $requested compatibility with SonarQube $release has not been verified." >&2
		echo "$requested"
	elif [[ "$supported" == *" $requested "* ]]; then
		echo "$requested"
	else
		echo "Java $requested is not supported by the configured mapping for SonarQube $release; supported versions:$supported" >&2
		return 1
	fi
}
