class Writewake < Formula
  desc "SSD health and disk-write tracking for Apple silicon Macs"
  homepage "https://writewake.com"
  url "https://github.com/glnarayanan/writewake/releases/download/v0.1.1/writewake-0.1.1-macos-arm64.zip"
  sha256 "7341e50a31c440014ef666ae26a96116e36d4534a88ec6c6bb4b862d52cba97b"
  license "MIT"

  depends_on arch: :arm64
  depends_on macos: :sequoia
  depends_on "smartmontools"

  def install
    bin.install "writewake"
  end

  def caveats
    <<~EOS
      History lives in ~/Library/Application Support/writewake and survives uninstall.
      If you staged the experimental pilot agent (com.writewake.monitor), stop it first:
        launchctl bootout gui/$(id -u)/com.writewake.monitor
      Then start the background watcher:
        brew services start writewake
    EOS
  end

  service do
    run [opt_bin/"writewake", "watch", "--quiet"]
    environment_variables PATH: std_service_path_env
    # Restart only after a crash. Clean stops and refusals (another watcher, storage limit) stay stopped.
    keep_alive crashed: true
    process_type :background
    # No log file: Homebrew logs are world-readable, and watcher errors can name local paths.
  end

  test do
    assert_equal "writewake #{version}", shell_output("#{bin}/writewake --version").strip
  end
end
