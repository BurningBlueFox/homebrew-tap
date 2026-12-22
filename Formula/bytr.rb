class Bytr < Formula
  desc "Inspect C++ object layouts and reorder fields to reduce padding"
  homepage "https://github.com/BurningBlueFox/bytr"
  url "https://github.com/BurningBlueFox/bytr/releases/download/v1.0.0/bytr-1.0.0.tar.gz"
  sha256 "3f48b0687fbd5089c0ac12c88550d65cf6b6f6de2aadb9c1bca3974e9f68ae70"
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
