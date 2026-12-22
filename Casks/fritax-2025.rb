cask "fritax-2025" do
  # NOTE: "2025" is not a version number, but an intrinsic part of the product name
  version "25.3.32"
  sha256 "20f2e6774773bd63250b8bf0d73d51212e3aa1378d0f87e218203f69cd2b1897"

  # NOTE: the URL is unversioned: Ringler's new download endpoint (since 2026-12)
  # always serves the latest build of FriTax 2025 (taxyear=2025) via a 302 to a
  # mirror. Each new build changes sha256.
  url "https://standalone.webupdate.ringler.ch/download?canton=FR&type=NP&taxyear=2025&channel=PROD&os=mac"
  name "FriTax 2025"
  desc "Tax declaration for the canton of Fribourg for the fiscal year 2025"
  homepage "https://www.fr.ch/impots/personnes-physiques/fritax/telecharger-fritax"

  # The 302 Location (…&version=25.3.26&…&name=FRITax_2025_25.3.26_Setup.dmg) and
  # the mirror's Content-Disposition filename both carry the version.
  livecheck do
    url :url
    regex(/FRITax[._-]2025[._-](\d+(?:\.\d+)+)[._-]Setup\.dmg/i)
    strategy :header_match
  end

  auto_updates true

  # install4j 10 installer. Default (vendor) installation directory is
  # "~/FriTax 2025"; tax data ("dataroot") is stored INSIDE that directory.
  installer script: {
    executable: "#{staged_path}/Installateur FriTax 2025.app/Contents/MacOS/JavaApplicationStub",
    args:       ["-q", "-dir", "#{Dir.home}/FriTax 2025"],
  }

  # The install4j uninstaller only removes the files it installed, so the
  # user's tax files in "~/FriTax 2025/dataroot" are kept.
  uninstall quit:   [
              "com.install4j.NP-FR-2025.557",
              "com.install4j.NP-FR-2025.81",
            ],
            script: {
              executable: "#{Dir.home}/FriTax 2025/FriTax 2025 désinstallateur.app/Contents/MacOS/JavaApplicationStub",
              args:       ["-q"],
            }

  # WARNING: zap deletes the user's tax declarations stored in "~/FriTax 2025/dataroot".
  zap trash: [
    "~/Desktop/FriTax 2025 de",
    "~/Desktop/FriTax 2025 fr",
    "~/FriTax 2025",
    "~/Library/Preferences/com.install4j.NP-FR-2025.*.plist",
    "~/Library/Saved Application State/com.install4j.NP-FR-2025.*.savedState",
  ]

  caveats do
    requires_rosetta
  end
end
