class ThemeScheduler < Formula
  desc "macOS sunrise/sunset appearance automation with launchd"
  homepage "https://github.com/wang-yzh/theme-scheduler"
  url "https://github.com/wang-yzh/theme-scheduler/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "ec04afbde60023b50f47110730f09a0be509bec8e3e9f84743c04b7f3ef13368"
  head "https://github.com/wang-yzh/theme-scheduler.git", branch: "main"

  depends_on "python@3.13"

  def install
    odie "ThemeScheduler is only supported on macOS" unless OS.mac?

    pkgshare.install "README.md", "config", "launchd", "scripts"

    python_bin = Formula["python@3.13"].opt_bin/"python3.13"

    (bin/"theme-scheduler-install").write <<~SH
      #!/bin/bash
      export THEME_SCHEDULER_PYTHON="#{python_bin}"
      exec "#{pkgshare}/scripts/install.sh" "$@"
    SH

    (bin/"theme-scheduler-uninstall").write <<~SH
      #!/bin/bash
      exec "#{pkgshare}/scripts/uninstall.sh" "$@"
    SH

    chmod 0755, bin/"theme-scheduler-install"
    chmod 0755, bin/"theme-scheduler-uninstall"
  end

  def caveats
    <<~EOS
      Run:
        theme-scheduler-install

      This installs the runtime files into:
        ~/Library/Application Support/ThemeScheduler
        ~/Library/LaunchAgents
    EOS
  end

  test do
    assert_predicate pkgshare/"scripts/install.sh", :exist?
    assert_predicate pkgshare/"scripts/uninstall.sh", :exist?
    assert_predicate pkgshare/"launchd/com.qlqwpy.theme-refresh-weekly.plist", :exist?
  end
end
