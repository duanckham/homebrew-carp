#!/usr/bin/env bash
set -euo pipefail

source_repo="${CARP_SOURCE_REPO:-duanckham/carp}"
formula_path="${1:-Formula/carp.rb}"

latest="$(
  gh release list --repo "$source_repo" --limit 100 \
    --json tagName,isDraft,publishedAt \
    --jq '[.[] | select(.isDraft | not) | select(.tagName | startswith("carp-release-"))]
          | sort_by(.publishedAt) | last | [.tagName, .publishedAt] | @tsv'
)"

IFS=$'\t' read -r tag published_at <<<"$latest"
if [[ -z "${tag:-}" || -z "${published_at:-}" ]]; then
  echo "no carp release found in ${source_repo}" >&2
  exit 1
fi
if [[ ! "$tag" =~ ^carp-release-([0-9]+\.[0-9]+\.[0-9]+)-[0-9a-f]+$ ]]; then
  echo "unexpected release tag: ${tag}" >&2
  exit 1
fi
version="${BASH_REMATCH[1]}"

assets="$(gh release view "$tag" --repo "$source_repo" --json assets --jq '.assets[].name')"
archive="$(grep -E '^carp-.*-macos-universal\.tar\.gz$' <<<"$assets" | head -n 1 || true)"
if [[ -z "$archive" ]]; then
  echo "release ${tag} has no macOS universal archive" >&2
  exit 1
fi
checksum_asset="${archive}.sha256"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
gh release download "$tag" --repo "$source_repo" --pattern "$checksum_asset" --dir "$tmp" --clobber
sha256="$(awk -v name="$archive" '$2 == name { print $1 }' "$tmp/$checksum_asset")"
if [[ ! "$sha256" =~ ^[0-9a-f]{64}$ ]]; then
  echo "invalid or missing SHA-256 for ${archive}" >&2
  exit 1
fi

revision="$(
  python3 -c 'import datetime, sys; print(int(datetime.datetime.fromisoformat(sys.argv[1].replace("Z", "+00:00")).timestamp()))' "$published_at"
)"
url="https://github.com/${source_repo}/releases/download/${tag}/${archive}"

mkdir -p "$(dirname "$formula_path")"
cat > "$formula_path" <<EOF
class Carp < Formula
  desc "Cloudflare WARP client over MASQUE"
  homepage "https://github.com/${source_repo}"
  url "${url}"
  sha256 "${sha256}"
  version "${version}"
  revision ${revision}
  license "MIT"

  depends_on :macos

  def install
    bin.install "carp"
  end

  test do
    assert_match "carp version", shell_output("#{bin}/carp --version")
  end
end
EOF

ruby -c "$formula_path" >/dev/null
echo "Updated ${formula_path} to ${version} revision ${revision} (${tag})"
