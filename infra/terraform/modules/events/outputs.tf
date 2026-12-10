output "queue_name" {
  value = aws_sqs_queue.transactions.name
}

output "queue_url" {
  value = aws_sqs_queue.transactions.url
}

output "queue_arn" {
  value = aws_sqs_queue.transactions.arn
}

output "dlq_name" {
  value = aws_sqs_queue.transactions_dlq.name
}

output "dlq_url" {
  value = aws_sqs_queue.transactions_dlq.url
}

output "lambda_function_name" {
  value = aws_lambda_function.processor.function_name
}