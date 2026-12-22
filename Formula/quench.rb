class QuenchMacOSRequirement < Requirement
  fatal true
  satisfy(build_env: false) { OS.mac? && MacOS.full_version >= "26.2" }

  def message
    "Quench needs macOS 26.2 or later."
  end
end

class Quench < Formula
  desc "Run language models on Apple silicon and serve them to your apps"
  homepage "https://github.com/DeeStiz/quench"
  url "https://github.com/DeeStiz/quench/releases/download/v0.2.0/quench-v0.2.0-macos-arm64.tar.gz"
  sha256 "4f1c4d6153189d9baea279a966020d12a9845dcf27d3867927a47ff959c7ab37"
  license "Apache-2.0"

  bottle do
    root_url "https://github.com/DeeStiz/quench/releases/download/v0.2.0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "2a93841e2252a99fdd8fcd73ccae850e615bcfea5447e2a7165b0da1229867e9"
  end

  depends_on arch: :arm64
  depends_on macos: :tahoe
  depends_on QuenchMacOSRequirement

  def install
    # The programs look for stages.metallib and each other in their own folder.
    libexec.install Dir["*"]
    bin.install_symlink Dir[libexec/"quench*"]
  end

  def caveats
    <<~TEXT
      Download a model with hf (brew install hf), then ask it something:
        hf download mlx-community/Qwen3.5-4B-4bit --local-dir ~/.quench/models/Qwen3.5-4B-4bit
        quench run Qwen3.5-4B-4bit "Why is the sky blue?"
    TEXT
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/quench --version")
    ENV["QUENCH_MODELS"] = testpath
    assert_match "No chat models", shell_output("#{bin}/quench list")
  end
end
