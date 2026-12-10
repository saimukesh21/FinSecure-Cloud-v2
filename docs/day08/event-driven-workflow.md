

\# Day 8 – Event-Driven Transaction Processing



\## 1. Architecture



The Day 8 workflow uses Amazon SQS Standard, AWS Lambda, an SQS dead-letter queue (DLQ), and the existing DynamoDB application table.



Flow:



1\. A producer publishes a transaction event to the SQS Standard queue.

2\. The Lambda event source mapping polls the queue with batch size 1.

3\. The Lambda validates the event and extracts its correlation and idempotency identifiers.

4\. The processor writes a successful event to the existing DynamoDB table.

5\. Conditional writes prevent duplicate processing.

6\. Failed messages are retried by SQS/Lambda integration and eventually routed to the DLQ according to the redrive policy.



No additional database or broker was created.



\## 2. AWS Resources



| Resource | Configuration |

|---|---|

| Source queue | finsecure-cloud-dev-day8-transactions |

| Dead-letter queue | finsecure-cloud-dev-day8-transactions-dlq |

| Processor | finsecure-cloud-dev-day8-processor |

| Runtime | Python 3.14 |

| Lambda memory | 128 MB |

| Lambda timeout | 30 seconds |

| Event source batch size | 1 |

| Source message retention | 4 days |

| DLQ message retention | 14 days |

| Visibility timeout | 180 seconds |

| Maximum receive count | 3 |

| Queue encryption | SQS-managed encryption |

| Lambda log retention | 7 days |



The Lambda function uses the existing DynamoDB table and application KMS key.



\## 3. IAM and Security



The Lambda execution role uses narrowly scoped permissions:



\- Receive, delete, and inspect messages on the Day 8 source queue.

\- Put items into the existing application DynamoDB table.

\- Use the existing application KMS key for the DynamoDB encrypted write.

\- Create log streams and write logs to the dedicated Lambda log group.



The function does not require VPC attachment for this SQS-to-DynamoDB workflow.



Only synthetic transaction data was used.



\## 4. Event Format



Example synthetic event:



```json

{

&#x20; "event\_id": "evt-day8-001",

&#x20; "event\_type": "transaction.completed",

&#x20; "transaction\_id": "txn-day8-001",

&#x20; "idempotency\_key": "idem-day8-001",

&#x20; "correlation\_id": "corr-day8-001",

&#x20; "amount": "500.00",

&#x20; "currency": "INR"

}

```



The processor validates required fields and records structured logs containing correlation IDs, event IDs, and transaction IDs.



\## 5. Idempotency



The processor uses a deterministic DynamoDB record identifier:



`DAY8#<idempotency\_key>`



A conditional PutItem operation uses:



`attribute\_not\_exists(record\_id)`



If the key already exists, the duplicate event is logged and ignored. The existing record is not overwritten.



\### Test result



The original event `evt-day8-001` was processed successfully.



A second event with the same idempotency key but a different event ID and amount was submitted.



Observed result:



\- Original amount remained INR 500.00.

\- Original event ID remained `evt-day8-001`.

\- The duplicate was logged as `Duplicate event ignored`.

\- No duplicate record overwrote the original transaction event.



\## 6. Retry and Dead-Letter Queue Test



A controlled failure event was submitted with:



`force\_failure: true`



This test hook deliberately raises an exception before the idempotency record is written.



Observed event:



\- Event ID: `evt-day8-fail-001`

\- Transaction ID: `txn-day8-fail-001`

\- Correlation ID: `corr-day8-fail-001`



CloudWatch logs confirmed the deliberate failure.



The source queue subsequently became empty, and the DLQ contained the original message.



DLQ inspection confirmed:



\- Original message body preserved.

\- Original event and correlation IDs preserved.

\- Source queue ARN recorded in `DeadLetterQueueSourceArn`.

\- `ApproximateReceiveCount` was 5 when inspected.

\- DLQ approximate available message count was 1.



The message was inspected without deleting or redriving it.



\## 7. SQS/Lambda Versus MSK/Kafka



| Area | SQS and Lambda | MSK/Kafka |

|---|---|---|

| Operating model | Managed queue and serverless processing | Managed Kafka brokers and distributed streaming |

| Scaling | Lambda concurrency and event source mapping | Partitions, brokers, and consumer groups |

| Ordering | Standard queues provide best-effort ordering | Ordering within a partition |

| Replay | Queue retention and DLQ redrive | Retained event logs and consumer offsets |

| Typical use | Asynchronous task and event processing | High-throughput event streaming |

| Operational complexity | Lower | Higher |

| Cost considerations | Pay for queue requests and Lambda execution | Broker and storage capacity costs |



SQS and Lambda were selected for this project because the required transaction workflow is asynchronous, message-oriented, and does not need Kafka's partitioned streaming capabilities.



\## 8. Limitations and Production Considerations



\- The application API remains a development implementation using in-memory data.

\- The Day 8 processor is a demonstration of event processing, not a complete production banking ledger.

\- The deliberate failure flag is a test hook and must not be enabled for normal production events.

\- Standard SQS queues do not guarantee strict message ordering.

\- Production deployments should add operational alarms, schema versioning, stronger event validation, and end-to-end monitoring.



\## 9. Day 8 Outcome



Implemented and tested:



\- SQS Standard transaction queue.

\- SQS dead-letter queue and redrive policy.

\- Lambda event processing.

\- DynamoDB conditional-write idempotency.

\- Correlation ID structured logging.

\- IAM permissions and KMS access.

\- Successful transaction processing.

\- Duplicate event rejection.

\- Controlled failure and automatic DLQ routing.



Evidence screenshots and final evidence collection are deferred until the project evidence pass.



