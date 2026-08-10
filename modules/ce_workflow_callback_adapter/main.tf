data "archive_file" "callback_adapter" {
  type        = "zip"
  output_path = "${path.module}/callback_adapter.zip"

  source {
    content  = <<-PYTHON
      import base64
      import boto3
      import hashlib
      import hmac
      import json
      import os
      import urllib.request

      def request(url, method, body, token=None):
          headers = {"Content-Type": "application/json"}
          if token:
              headers["Authorization"] = f"Bearer {token}"
          req = urllib.request.Request(url, data=json.dumps(body).encode(), headers=headers, method=method)
          with urllib.request.urlopen(req, timeout=10) as response:
              return json.loads(response.read() or b"{}")

      def handler(event, _context):
          body = event.get("body", "")
          if event.get("isBase64Encoded"):
              body = base64.b64decode(body).decode()
          credentials = json.loads(
              boto3.client("secretsmanager").get_secret_value(
                  SecretId=os.environ["PORT_SECRET_ARN"]
              )["SecretString"]
          )
          supplied = event.get("headers", {}).get("x-port-signature", "")
          expected = hmac.new(credentials["webhook_secret"].encode(), body.encode(), hashlib.sha256).hexdigest()
          if not hmac.compare_digest(supplied, expected):
              return {"statusCode": 401, "body": "Invalid signature"}

          payload = json.loads(body)
          node_run_id = payload.get("callback", {}).get("node_run_id")
          if not node_run_id:
              return {"statusCode": 204, "body": ""}

          token = request(
              "https://api.port.io/v1/auth/access_token",
              "POST",
              {"clientId": credentials["client_id"], "clientSecret": credentials["client_secret"]},
          )["accessToken"]

          event_name = payload["event"]
          status = payload["deployment"]["status"]
          stage = payload["deployment"]["stage"]
          terminal = {
              "plan_completed": "SUCCESS",
              "apply_completed": "SUCCESS",
              "execution_failed": "FAILED",
          }.get(event_name)
          update = {"status": "COMPLETED" if terminal else "IN_PROGRESS", "output": {"stage": stage}}
          if terminal:
              update["result"] = terminal
          request(f"https://api.port.io/v1/workflows/nodes/runs/{node_run_id}", "PATCH", update, token)
          try:
              request(
                  f"https://api.port.io/v1/workflows/nodes/runs/{node_run_id}/logs",
                  "POST",
                  {"logs": [{"level": "ERROR" if terminal == "FAILED" else "INFO", "message": f"Terraform CE: {stage} ({status})"}]},
                  token,
              )
          except Exception:
              pass
          return {"statusCode": 200, "body": ""}
    PYTHON
    filename = "lambda_function.py"
  }
}

resource "aws_secretsmanager_secret" "port_credentials" {
  name_prefix = "ce-port-callback-"
}

resource "aws_secretsmanager_secret_version" "port_credentials" {
  secret_id = aws_secretsmanager_secret.port_credentials.id
  secret_string = jsonencode({
    client_id      = var.port_client_id
    client_secret  = var.port_client_secret
    webhook_secret = var.ce_webhook_secret
  })
}

resource "aws_iam_role" "callback_adapter" {
  name_prefix = "ce-port-callback-"
  assume_role_policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{ Effect = "Allow", Principal = { Service = "lambda.amazonaws.com" }, Action = "sts:AssumeRole" }]
  })
}

resource "aws_iam_role_policy" "callback_adapter" {
  role = aws_iam_role.callback_adapter.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      { Effect = "Allow", Action = ["logs:CreateLogGroup", "logs:CreateLogStream", "logs:PutLogEvents"], Resource = "*" },
      { Effect = "Allow", Action = ["secretsmanager:GetSecretValue"], Resource = aws_secretsmanager_secret.port_credentials.arn },
    ]
  })
}

resource "aws_lambda_function" "callback_adapter" {
  function_name    = "ce-port-workflow-callback"
  role             = aws_iam_role.callback_adapter.arn
  handler          = "lambda_function.handler"
  runtime          = "python3.12"
  filename         = data.archive_file.callback_adapter.output_path
  source_code_hash = data.archive_file.callback_adapter.output_base64sha256
  timeout          = 15

  environment {
    variables = {
      PORT_SECRET_ARN = aws_secretsmanager_secret.port_credentials.arn
    }
  }
}

resource "aws_lambda_function_url" "callback_adapter" {
  function_name      = aws_lambda_function.callback_adapter.function_name
  authorization_type = "NONE"
}

resource "aws_lambda_permission" "callback_adapter_url" {
  statement_id           = "AllowPublicFunctionUrlInvoke"
  action                 = "lambda:InvokeFunctionUrl"
  function_name          = aws_lambda_function.callback_adapter.function_name
  principal              = "*"
  function_url_auth_type = "NONE"
}

output "url" {
  value = aws_lambda_function_url.callback_adapter.function_url
}
