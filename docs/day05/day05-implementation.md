\# Day 5 — Banking API Implementation



\## Objective



Build and test customer, account and transfer APIs using Python FastAPI.



\## Technology



\- Python 3.15.2

\- FastAPI 0.166.0

\- Uvicorn 0.56.0

\- Pytest 9.2.0

\- HTTPX 0.29.0



\## Implemented endpoints



| Method | Endpoint | Purpose |

|---|---|---|

| GET | `/health` | Liveness |

| GET | `/health/ready` | Readiness |

| POST | `/customers` | Create customer |

| GET | `/customers/{customer\_id}` | Retrieve customer |

| POST | `/accounts` | Create account |

| GET | `/accounts/{account\_id}` | Retrieve account |

| POST | `/transfers` | Execute transfer |

| GET | `/transfers/{transfer\_id}` | Retrieve transfer |



\## Implemented controls



\- Request validation using Pydantic.

\- Customer email validation.

\- Positive transfer amount validation.

\- Account existence and currency checks.

\- Insufficient balance rejection.

\- Same-account transfer rejection.

\- Idempotency-Key support.

\- JSON structured application logging.

\- Health and readiness endpoints.

\- Automatic OpenAPI documentation.



\## Runtime validation



\- Customer creation succeeded.

\- Two INR accounts created successfully.

\- INR 500 transfer completed.

\- Source balance verified at INR 4,500.

\- Destination balance verified at INR 1,500.

\- Insufficient balance request rejected with HTTP 422.



\## Automated testing



12 automated tests passed.



See `test-report.md`.



\## API documentation and collection



\- API documentation: `api-documentation.md`

\- Postman collection: `../../postman/FinSecure-Day5.postman\_collection.json`

\- Swagger UI: `/docs`

\- OpenAPI JSON: `/openapi.json`



\## Storage limitation



The Day 5 API currently uses in-memory storage. Data and idempotency records do not survive application restarts. This is a local development implementation, not a production-ready banking service.



The existing private RDS infrastructure was not modified by this local API implementation.



\## Evidence



Screenshots and final evidence collection are deferred until the final project evidence pass.

