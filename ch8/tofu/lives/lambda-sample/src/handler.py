import os
import json
import boto3
import tempfile

from pathlib import Path
from datetime import datetime, timezone, timedelta
from cryptography import x509
from certbot import main as certbot_main


secrets = boto3.client("secretsmanager")
acm = boto3.client("acm")

DOMAIN = os.environ["DOMAIN"]
ACME_EMAIL = os.environ["ACME_EMAIL"]
SECRET_ID = os.environ.get("SECRET_ID", "certificate")
ACM_CERTIFICATE_ARN = os.environ["ACM_CERTIFICATE_ARN"]

RENEW_BEFORE_DAYS = 30


def get_current_certificate():
    try:
        response = secrets.get_secret_value(
            SecretId=SECRET_ID
        )

        return json.loads(response["SecretString"])

    except secrets.exceptions.ResourceNotFoundException:
        return None


def needs_renewal(current):
    if not current:
        return True

    certificate = x509.load_pem_x509_certificate(
        current["cert"].encode()
    )

    remaining = (
        certificate.not_valid_after_utc
        - datetime.now(timezone.utc)
    )

    print(f"Certificate expires in {remaining.days} days")

    return remaining <= timedelta(days=RENEW_BEFORE_DAYS)


def generate_certificate():
    with tempfile.TemporaryDirectory(
        prefix="certbot-",
        dir="/tmp"
    ) as directory:

        base_dir = Path(directory)

        config_dir = base_dir / "config"
        work_dir = base_dir / "work"
        logs_dir = base_dir / "logs"

        print(f"Generating certificate for {DOMAIN}")

        result = certbot_main.main([
            "certonly",
            "--dns-route53",
            "--non-interactive",
            "--agree-tos",
            "--email", ACME_EMAIL,
            "--domain", DOMAIN,
            "--cert-name", "example",
            "--config-dir", str(config_dir),
            "--work-dir", str(work_dir),
            "--logs-dir", str(logs_dir)
        ])

        if result not in (None, 0):
            raise RuntimeError(
                "Certbot failed to generate certificate"
            )

        cert_dir = config_dir / "live" / "example"

        return {
            "cert": (cert_dir / "cert.pem").read_text(),
            "key": (cert_dir / "privkey.pem").read_text(),
            "chain": (cert_dir / "chain.pem").read_text()
        }


def save_certificate(certificate):
    secret_string = json.dumps(certificate)

    try:
        secrets.put_secret_value(
            SecretId=SECRET_ID,
            SecretString=secret_string
        )

        print(f"Updated secret: {SECRET_ID}")

    except secrets.exceptions.ResourceNotFoundException:
        secrets.create_secret(
            Name=SECRET_ID,
            SecretString=secret_string
        )

        print(f"Created secret: {SECRET_ID}")


def update_acm_certificate(certificate):
    print(f"Updating ACM certificate: {ACM_CERTIFICATE_ARN}")

    response = acm.import_certificate(
        CertificateArn=ACM_CERTIFICATE_ARN,
        Certificate=certificate["cert"].encode(),
        PrivateKey=certificate["key"].encode(),
        CertificateChain=certificate["chain"].encode()
    )

    certificate_arn = response["CertificateArn"]

    print(f"Updated ACM certificate: {certificate_arn}")

    return certificate_arn


def lambda_handler(event, context):
    print("Starting certificate rotation")

    current = get_current_certificate()

    if not needs_renewal(current):
        return {
            "status": "skipped",
            "reason": "Certificate is still valid"
        }

    certificate = generate_certificate()

    certificate_arn = update_acm_certificate(certificate)

    save_certificate(certificate)

    return {
        "status": "success",
        "domain": DOMAIN,
        "secret_id": SECRET_ID,
        "certificate_arn": certificate_arn
    }