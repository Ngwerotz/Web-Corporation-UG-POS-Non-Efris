import "package:flutter_test/flutter_test.dart";
import "package:web_pos/models.dart";

void main() {
  test("formats shilling amounts", () {
    expect(ugx(2800), "UGX 2,800");
    expect(ugx(1000000), "UGX 1,000,000");
  });
}