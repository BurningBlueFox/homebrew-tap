class Bytr < Formula
  desc "Inspect C++ object layouts and reorder fields to reduce padding"
  homepage "https://github.com/BurningBlueFox/bytr"
  url "https://github.com/BurningBlueFox/bytr/releases/download/v1.0.2/bytr-1.0.2.tar.gz"
  sha256 "7ad86e447a76604ad7c0c413c942af0ca9f71cbf5b4ccec134b45680f1139d21"
  license "MIT"

  depends_on "cmake" => :build
  depends_on "ninja" => :build
  depends_on "llvm"

  def install
    system "cmake", "-S", ".", "-B", "build", "-G", "Ninja",
                    "-DLLVM_ROOT=#{Formula["llvm"].opt_prefix}", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    assert_equal "bytr #{version}", shell_output("#{bin}/bytr --version").strip
    (testpath/"packet.hpp").write <<~CPP
      #include <stddef.h>
      struct Packet { char tag; int count; char flag; };
      static_assert(offsetof(Packet, count) == 4);
    CPP
    output = shell_output("#{bin}/bytr --no-cache --list packet.hpp")
    assert_match "Packet  12 B", output
  end
end
