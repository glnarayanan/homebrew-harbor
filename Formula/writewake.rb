class Writewake < Formula
  desc "SSD health and disk-write tracking for Apple silicon Macs"
  homepage "https://writewake.com"
  url "https://github.com/glnarayanan/writewake/releases/download/v0.1.2/writewake-0.1.2-macos-arm64.zip"
  sha256 "342bfb1d863846df5e55378ecf4c9a9e9c7ea0ce9fcdd1f87cb09422b7279a7e"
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
