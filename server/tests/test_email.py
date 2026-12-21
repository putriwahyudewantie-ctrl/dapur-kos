from app.core.email import render_email


def test_verify_email_template_renders_action():
    html = render_email(
        "verify_email.html",
        user_name="Koki",
        action_url="dapurkos://auth/verify-email?token=abc",
        expires_minutes=15,
    )
    assert "dapurkos://auth/verify-email?token=abc" in html
    assert "Verifikasi email" in html
    assert "Koki" in html
    assert "15 menit" in html


def test_magic_link_template_renders_action():
    html = render_email(
        "magic_link.html",
        user_name=None,
        action_url="dapurkos://auth/magic-link?token=abc",
        expires_minutes=15,
    )
    assert "dapurkos://auth/magic-link?token=abc" in html
    assert "Masuk ke Dapur Kos" in html
    assert "Sobat Dapur Kos" in html


def test_otp_template_renders_code():
    html = render_email("otp.html", otp_code="123456", expires_minutes=10)
    assert "123456" in html
    assert "10 menit" in html


def test_password_reset_template_renders_action():
    html = render_email(
        "password_reset.html",
        user_name="Koki",
        action_url="dapurkos://auth/reset-password?token=abc",
        expires_minutes=15,
    )
    assert "dapurkos://auth/reset-password?token=abc" in html
    assert "Atur ulang password" in html


def test_templates_escape_user_input():
    html = render_email(
        "magic_link.html",
        user_name="<script>alert(1)</script>",
        action_url="dapurkos://auth/magic-link?token=abc",
        expires_minutes=15,
    )
    assert "<script>" not in html
    assert "&lt;script&gt;" in html
