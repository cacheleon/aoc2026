#include <iostream>
#include <cstdio>
#include <vector>
#include <string>
using namespace std;

int main() {
  FILE* f = fopen("input.txt", "rb");
  fseek(f, 0, SEEK_END);
  int sz = ftell(f);
  fseek(f, 0, SEEK_SET);
  vector<char> buf(sz + 1);
  fread(buf.data(), 1, sz, f);
  buf[sz] = '\n';

  vector<string> grid;
  for (int i = 0, s = 0; i <= sz; ++i)
    if (buf[i] == '\n') {
      if (i > s) grid.emplace_back(&buf[s], i - s);
      s = i + 1;
    }

  int n = grid.size(), m = grid[0].size();
  // pad grid so corners never go out of bounds
  int W = n + m;
  vector<char> g((n + 2 * m) * W, 0);

  // corner shift is dy*W - dx = k[q] - k[p] where k = col*W - row
  vector<int> col, k, c1, c2, nxt;
  for (int i = 0; i < n; ++i) {
    for (int j = 0; j < m; ++j) {
      if (grid[i][j] != '#') continue;
      int idx = (i + m) * W + (j + n);
      g[idx] = 1;
      col.push_back(j);
      k.push_back(j * W - i);
      c1.push_back(idx - k.back());
      c2.push_back(idx + k.back());
    }
    nxt.resize(col.size(), col.size());
  }

  int T = col.size();
  long long ans = 0;
  for (int p = 0; p < T; ++p)
    for (int q = nxt[p]; q < T; ++q)
      ans += g[c1[p] + k[q]] & g[c2[q] - k[p]] & (col[q] >= col[p]);

  cout << ans << "\n";
}
