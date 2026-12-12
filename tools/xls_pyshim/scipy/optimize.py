"""scipy.optimize shim — 只供應 estimator model 擬合用到的 `nnls`。

scipy 本體不 vendor(體積/建置面太大);XLS estimator_model.py 只用
`opt.nnls(A, b)`(non-negative least squares)。此處以純 python 實作標準
Lawson-Hanson active-set 演算法,搭配真 numpy(計算、矩陣運算)。
XLS 的模型項數不大(數十),效能與精度皆足。

演算法(Lawson & Hanson 1974 / scipy.nnls 同款):
  迴圈直到剩餘梯度無正分量:
    1. 自「被動集」外挑 w 最大者入被動集
    2. 解被動集上的無約束 LS(Gaussian elimination + partial pivoting)
    3. 若解全 >= 0 → 採用;否則朝 z 方向步進到第一個歸零分量,該分量出集
"""
import numpy as np


def _solve_gauss(A, b):
    """解 A z = b(方陣);奇異時退回極小 ridge(計量皮毛差可接受)。"""
    n = A.shape[0]
    M = [[float(A[i][j]) for j in range(n)] + [float(b[i])] for i in range(n)]
    for col in range(n):
        piv = max(range(col, n), key=lambda r: abs(M[r][col]))
        if abs(M[piv][col]) < 1e-12 * max(1.0, abs(M[col][col])):
            M[col][col] += 1e-12  # ridge fallback
        else:
            M[col], M[piv] = M[piv], M[col]
        for r in range(col + 1, n):
            f = M[r][col] / M[col][col]
            if f == 0.0:
                continue
            for c in range(col, n + 1):
                M[r][c] -= f * M[col][c]
    z = [0.0] * n
    for r in reversed(range(n)):
        s = M[r][n] - sum(M[r][c] * z[c] for c in range(r + 1, n))
        z[r] = s / M[r][r]
    return np.array(z, dtype=float)


def nnls(A, b):
    A = np.array(A, dtype=float)
    b = np.array(b, dtype=float)
    m, n = A.shape
    AtA = np.dot(A.T, A)
    Atb = np.dot(A.T, b)
    x = np.zeros(n)
    passive = np.zeros(n, dtype=bool)
    w = Atb - np.dot(AtA, x)
    eps = np.finfo(float).eps
    tol = 10.0 * eps * n * max(float(np.max(np.abs(Atb))) if n else 0.0, 1.0)
    for _ in range(3 * n + 1):
        if bool(np.all(passive)):
            break
        idx_free = [i for i in range(n) if not passive[i]]
        w = Atb - np.dot(AtA, x)
        j = max(idx_free, key=lambda i: float(w[i]))
        if float(w[j]) <= tol:
            break
        passive[j] = True
        while True:
            idx = [i for i in range(n) if passive[i]]
            sub = np.array([[float(AtA[i][k]) for k in idx] for i in idx])
            z_sub = _solve_gauss(sub, np.array([float(Atb[i]) for i in idx]))
            z = np.zeros(n)
            for k, i in enumerate(idx):
                z[i] = z_sub[k]
            if float(np.min(z[idx])) >= -tol:
                for i in idx:
                    x[i] = z[i]
                break
            alpha = min(
                float(x[i] / (x[i] - z[i]))
                for i in idx if float(z[i]) <= -tol and float(x[i] - z[i]) != 0.0
            )
            x = x + alpha * (z - x)
            for i in idx:
                if abs(float(x[i])) <= tol:
                    x[i] = 0.0
                    passive[i] = False
            if not any(bool(p) for p in passive):
                break
    rnorm = float(np.linalg.norm(np.dot(A, x) - b))
    return x, rnorm
