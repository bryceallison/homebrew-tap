class Quire < Formula
  desc "Make chaptered M4B audiobooks from ripped CD tracks"
  homepage "https://github.com/bryceallison/quire"
  url "https://github.com/bryceallison/quire/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "85303717f842106d9f8f1f4c5a5bf136d8bfeb07388af4a04dbbf48bdedf227c"
  license "MIT"

  depends_on "go" => :build
  depends_on "ffmpeg"

  def install
    ldflags = "-s -w -X github.com/bryceallison/quire/internal/cli.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/quire"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/quire --version")

    (testpath/"book").mkpath
    system Formula["ffmpeg"].opt_bin/"ffmpeg", "-v", "error", "-f", "lavfi",
           "-i", "sine=duration=1", "-c:a", "alac",
           "-metadata", "title=Chapter One", "-metadata", "album=Test Book",
           "-metadata", "track=1", testpath/"book/1-01 Chapter One.m4a"
    system bin/"quire", "merge", testpath/"book", "--quiet", "--encoder", "aac"
    assert_path_exists testpath/"Test Book.m4b"
  end
end
