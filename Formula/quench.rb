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
  url "https://github.com/DeeStiz/quench/releases/download/v0.3.4/quench-v0.3.4-macos-arm64.tar.gz"
  sha256 "00f293f2f6f664bbe5522c31fe1f70e81b57b852d903042a0c57313704041db7"
  license "Apache-2.0"

  bottle do
    root_url "https://github.com/DeeStiz/quench/releases/download/v0.3.4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "c76381486b2a4ab9b88a784013dee4883ea4cda284eb4eea46fb4f655aacecf1"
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
