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
  url "https://github.com/DeeStiz/quench/releases/download/v0.3.1/quench-v0.3.1-macos-arm64.tar.gz"
  sha256 "f33972f7bd54ddeae7c50739caff279bd0d19c1f0553786d212b9a4b0d69e322"
  license "Apache-2.0"

  bottle do
    root_url "https://github.com/DeeStiz/quench/releases/download/v0.3.1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "c3109ef5d0d7f96db1e0f58797dbef71420ecc2ffda536b79daa54f6971cc214"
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
