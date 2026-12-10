
import json
import os
import ssl
from pathlib import Path

import boto3
import pg8000

secrets_client = boto3.client("secretsmanager")

SECRET_ARN = os.environ["DB_SECRET_ARN"]
DB_HOST = os.environ["DB_HOST"]
DB_PORT = int(os.environ.get("DB_PORT", "5432"))
DB_NAME = os.environ["DB_NAME"]

SQL_DIR = Path(__file__).parent


def get_database_credentials():
    response = secrets_client.get_secret_value(
        SecretId=SECRET_ARN
    )
    return json.loads(response["SecretString"])


def execute_sql_file(cursor, filename):
    sql = (SQL_DIR / filename).read_text(encoding="utf-8")

    cleaned_lines = [
        line for line in sql.splitlines()
        if not line.strip().startswith("--")
    ]
    cleaned_sql = "\n".join(cleaned_lines)

    statements = [
        statement.strip()
        for statement in cleaned_sql.split(";")
        if statement.strip()
    ]

    for statement in statements:
        cursor.execute(statement)

    return len(statements)


def lambda_handler(event, context):
    credentials = get_database_credentials()

    connection = pg8000.connect(
        host=DB_HOST,
        port=DB_PORT,
        database=DB_NAME,
        user=credentials["username"],
        password=credentials["password"],
        ssl_context=ssl.create_default_context(),
        timeout=15
    )

    try:
        cursor = connection.cursor()
        action = event.get("action", "test_connection")

        if action == "test_connection":
            cursor.execute(
                "SELECT current_database(), "
                "current_user, version()"
            )
            result = cursor.fetchone()

            return {
                "status": "CONNECTED",
                "database": result[0],
                "database_user": result[1],
                "tls": "enabled",
                "server_version": result[2].split(",")[0]
            }

        if action != "apply_schema_and_seed":
            raise ValueError("Unsupported action")

        schema_statements = execute_sql_file(
            cursor, "schema.sql"
        )

        seed_statements = execute_sql_file(
            cursor, "seed.sql"
        )

        connection.commit()

        counts = {}

        for table in (
            "customers",
            "accounts",
            "transactions",
            "audit_events"
        ):
            cursor.execute(
                f"SELECT COUNT(*) FROM {table}"
            )
            counts[table] = cursor.fetchone()[0]

        return {
            "status": "SUCCESS",
            "schema_statements": schema_statements,
            "seed_statements": seed_statements,
            "record_counts": counts
        }

    except Exception:
        connection.rollback()
        raise

    finally:
        connection.close()
