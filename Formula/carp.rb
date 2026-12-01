class Carp < Formula
  desc "Cloudflare WARP client over MASQUE"
  homepage "https://github.com/duanckham/carp"
  url "https://github.com/duanckham/carp/releases/download/carp-release-0.1.0-8fb4d60b91e5/carp-0.1.0-8fb4d60b91e5-macos-universal.tar.gz"
  sha256 "9a5d9f065f2df70d2bcb525ebe6da0f12d8ed015e613b34d5bb0cfe4de37975c"
  license "MIT"
  revision 1796107821

  depends_on :macos

  def install
    bin.install "carp"
  end

  test do
    assert_match "carp version", shell_output("#{bin}/carp --version")
  end
end
