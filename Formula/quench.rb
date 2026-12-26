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
  url "https://github.com/DeeStiz/quench/releases/download/v0.3.6/quench-v0.3.6-macos-arm64.tar.gz"
  sha256 "d7c32f054e9cfb8420e0fc9983fa3ba52284f69c4e5224f40308c419cede45aa"
  license "Apache-2.0"

  bottle do
    root_url "https://github.com/DeeStiz/quench/releases/download/v0.3.6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "1f457bb4cf47bb25bcde784b7d264f89881f4980038fb165421568e6cbde4f9d"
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
      See which models you have, including those of LM Studio and the Hugging Face cache:
        quench list
      If there are none, download one with hf (brew install hf), then ask it something:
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
