#!/usr/bin/env bash
set -euo pipefail

source "$(dirname "$0")/../templates/select_java_version.sh"

check_selection() {
	local version="$1" requested="$2" expected="$3" actual
	actual=$(select_java_version "/opt/sonarqube/lib/sonar-application-$version.jar" "$requested")
	if [[ "$actual" != "$expected" ]]; then
		echo "Expected Java $expected for $version ($requested), got $actual" >&2
		exit 1
	fi
}

check_failure() {
	if select_java_version "$1" "$2" >/dev/null 2>&1; then
		echo "Expected selection to fail for $1 ($2)" >&2
		exit 1
	fi
}

check_selection 10.8.1.123 auto 17
check_selection 2025.1.8.123366 auto 21
check_selection 2025.6.1.123 auto 21
check_selection 2026.1.0.119033 auto 25
check_selection 2026.5.4.134003 auto 25
check_selection 2026.5.4.134003 21 21
check_selection 2027.1.0.123 21 21

check_failure /opt/sonarqube/lib/sonar-application-2025.1.8.123366.jar 25
check_failure /opt/sonarqube/lib/sonar-application-2026.5.4.134003.jar 17
check_failure /opt/sonarqube/lib/sonar-application-2026.6.0.123.jar auto
check_failure /opt/sonarqube/lib/sonar-application-unknown.jar auto
check_failure /opt/sonarqube/lib/sonar-application-2027.1.0.123.jar 99
echo "Java selection tests passed."
