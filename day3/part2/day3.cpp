#include <iostream>
#include <cstdio>
#include <vector>
#include <string>
#include <chrono>
using namespace std;

int main() {
  auto start = chrono::steady_clock::now();

  ios_base::sync_with_stdio(false);
  cin.tie(nullptr);

  freopen("input.txt", "r", stdin);

  vector<string> grid;
  string line;
  while (cin >> line)
    grid.emplace_back(line);

  vector<pair<int, int>> pos;
  int n = grid.size(), m = grid[0].size();
  for (int i = 0; i < n; ++i)
    for (int j = 0; j < m; ++j)
      if (grid[i][j] == '#') pos.emplace_back(i, j);

  size_t lo = 0;
  long long ans = 0;
  for (auto [x, y] : pos) {
    while (lo < pos.size() && pos[lo].first <= x) ++lo;
    for (size_t q = lo; q < pos.size(); ++q) { 
      auto [a, b] = pos[q];  

      int dx = a - x, dy = b - y;

      if (dy < 0) continue;
      
      int r1 = x + dy, c1 = y - dx;
      int r2 = a + dy, c2 = b - dx;

      if (r1 >= 0 && c1 >= 0 && r1 < n && c1 < m && grid[r1][c1] == '#' &&
          r2 >= 0 && c2 >= 0 && r2 < n && c2 < m && grid[r2][c2] == '#') ++ans;
    }
  }

  auto end = chrono::steady_clock::now();
  cerr << "time: " << chrono::duration<double, milli>(end - start).count() << " ms\n";
  cout << ans;

}
