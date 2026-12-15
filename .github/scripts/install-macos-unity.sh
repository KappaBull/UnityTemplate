#!/usr/bin/env bash
set -euo pipefail

module="${1:?Unity module ID is required}"
version="$(sed -n 's/^m_EditorVersion: //p' ProjectSettings/ProjectVersion.txt | tr -d '\r')"
: "${version:?Unity Editor version is required}"

curl -fsSL https://unity.com/install.sh | UNITY_CLI_CHANNEL=beta bash
unity="$HOME/.unity/bin/unity"
echo "$HOME/.unity/bin" >> "$GITHUB_PATH"

# GameCI looks for the Editor at the default Hub path on macOS.
install_root="/Applications/Unity/Hub/Editor"
mkdir -p "$install_root"
"$unity" install-path --set "$install_root"
"$unity" install "$version" --module "$module" --child-modules --yes --accept-eula --non-interactive

editor="$install_root/$version/Unity.app/Contents/MacOS/Unity"
if [[ ! -x "$editor" ]]; then
  echo "::error::Unity Editor $version was not installed at the path required by GameCI"
  exit 1
fi
echo "UNITY_EDITOR_EXECUTABLE=$editor" >> "$GITHUB_ENV"
