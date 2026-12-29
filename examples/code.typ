#import "../src/lib.typ": *

// Show-rule route: every fenced block in this document gets the house style.
#show raw.where(block: true): code-style(line-numbers: true)

= Show rule: `code-style`

Every fenced block is styled automatically:

```python
def filter_grau(bild):
    for zeile in bild:
        for pixel in zeile:
            pixel = round(sum(pixel) / 3)
    return bild


def filter_spiegeln(bild):
    gespiegelt = []
    for zeile in bild:
        gespiegelt.append(list(reversed(zeile)))
    return gespiegelt
```

= Standalone: `code`

The `code` function styles one block on the spot — here with highlighted
lines, as for a "mark the lines that ..." task:

#code(
  "public class Bild {\n    private int[][] pixel;\n\n    public Bild(int[][] pixel) {\n        this.pixel = pixel;\n    }\n\n    public void spiegeln() {\n        int n = pixel.length;\n        for (int i = 0; i < n; i++) {\n            for (int j = 0; j < n / 2; j++) {\n                int tmp = pixel[i][j];\n                pixel[i][j] = pixel[i][n - 1 - j];\n                pixel[i][n - 1 - j] = tmp;\n            }\n        }\n    }\n}",
  lang: "java",
  line-numbers: true,
  highlight: (12, 13, 14),
)

Without line numbers, and breakable:

#code(
  "for i in range(len(bild)):\n    for j in range(len(bild[i])):\n        bild[i][j] = 255 - bild[i][j]\n",
  lang: "python",
  breakable: true,
)
