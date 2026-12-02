<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login Admin - SipinjamRuang</title>
    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    
    <!-- Google Font: Inter -->
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">

    <style>
        body {
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, sans-serif;
            background-color: #f8fafc;
            color: #1e293b;
            min-height: 100vh;
            display: flex;
            flex-direction: column;
        }

        .app-navbar {
            background-color: #ffffff;
            border-bottom: 1px solid #e2e8f0;
        }

        .brand-logo {
            font-weight: 700;
            color: #0f172a;
            font-size: 1.15rem;
            letter-spacing: -0.02em;
        }

        .auth-card {
            background: #ffffff;
            border: 1px solid #e2e8f0;
            border-radius: 12px;
            max-width: 400px;
            width: 100%;
        }

        .btn-primary-dark {
            background-color: #0f172a;
            color: #ffffff;
            font-weight: 600;
            padding: 10px;
            border-radius: 8px;
            border: none;
        }
        .btn-primary-dark:hover {
            background-color: #1e293b;
            color: #ffffff;
        }
    </style>
</head>
<body>

    <header class="app-navbar py-3">
        <div class="container d-flex align-items-center justify-content-between">
            <a class="brand-logo text-decoration-none d-flex align-items-center gap-2" href="index.jsp">
                <i class="bi bi-grid-3x3-gap-fill text-primary"></i>
                <span>SipinjamRuang</span>
                <span class="badge bg-light text-secondary border fw-normal" style="font-size: 0.7rem;">PSDKU</span>
            </a>
            <a href="index.jsp" class="btn btn-outline-secondary btn-sm fw-semibold">
                Kembali ke Beranda
            </a>
        </div>
    </header>

    <main class="container my-auto py-5 d-flex justify-content-center">
        <div class="auth-card p-4 shadow-sm">
            <div class="text-center mb-4">
                <div class="d-inline-flex p-3 rounded-circle bg-light mb-3 border">
                    <i class="bi bi-shield-lock-fill text-primary fs-3"></i>
                </div>
                <h1 class="h5 fw-bold text-slate-900 mb-1">Login Admin PSDKU</h1>
                <p class="text-muted small mb-0">Portal persetujuan dan pengelolaan peminjaman</p>
            </div>

            <% 
                String status = request.getParameter("status");
                String message = request.getParameter("message");
                if ("error".equals(status) && message != null) {
            %>
                <div class="alert alert-danger border-0 small py-2" role="alert">
                    <i class="bi bi-exclamation-triangle-fill me-1"></i> <%= java.net.URLDecoder.decode(message, "UTF-8") %>
                </div>
            <% } %>

            <form action="LoginServlet" method="POST">
                <input type="hidden" name="user_type" value="admin">
                
                <div class="mb-3">
                    <label class="form-label small fw-semibold text-secondary">Username / Email Admin</label>
                    <input type="text" name="username" class="form-control" placeholder="Masukkan username admin" required>
                </div>

                <div class="mb-4">
                    <label class="form-label small fw-semibold text-secondary">Password</label>
                    <input type="password" name="password" class="form-control" placeholder="Masukkan password" required>
                </div>

                <button type="submit" class="btn btn-primary-dark w-100">
                    Masuk Sebagai Admin
                </button>
            </form>

            <div class="text-center mt-4 pt-3 border-top">
                <span class="text-muted small">Login Mahasiswa? <a href="login-mahasiswa.jsp" class="text-primary text-decoration-none fw-semibold">Klik di sini</a></span>
            </div>
        </div>
    </main>

</body>
</html>