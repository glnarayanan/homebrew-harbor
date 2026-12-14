class Writewake < Formula
  desc "SSD health and disk-write tracking for Apple silicon Macs"
  homepage "https://writewake.com"
  url "https://github.com/glnarayanan/writewake/releases/download/v0.1.0/writewake-0.1.0-macos-arm64.zip"
  sha256 "9225005d8face6947c9358df664a69389846b69c9697b1253454ace6f995e32e"
  license "MIT"

  depends_on arch: :arm64
  depends_on macos: :sequoia
  depends_on "smartmontools"

  def install
    bin.install "writewake"
  end

  def caveats
    <<~EOS
      History lives in ~/Library/Application Support/Writewake and survives uninstall.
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
