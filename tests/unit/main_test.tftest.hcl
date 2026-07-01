# Unit Tests for tf-atom-sns-topic-policy-aws
#
# These tests use a mock AWS provider — no real AWS calls are made.
# Run with:         terraform test -test-directory=tests/unit
# Run verbose:      terraform test -test-directory=tests/unit -verbose
# Run a single run: terraform test -test-directory=tests/unit -run "creates_when_enabled"
#
# NOTE: assertions target values that are KNOWN at plan time under a mock
# provider (the tf-label id, resource count, input pass-throughs, and the
# `enabled` output). Computed attributes such as the topic policy's own id
# are unknown under a mock provider and MUST NOT be asserted on.

mock_provider "aws" {}

variables {
  # tf-label context — produces id "eg-test-thing"
  namespace = "eg"
  stage     = "test"
  name      = "thing"

  # module's own required inputs
  topic_arn = "arn:aws:sns:us-east-1:123456789012:eg-test-thing"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "AllowPublish"
        Effect    = "Allow"
        Principal = { Service = "cloudwatch.amazonaws.com" }
        Action    = "SNS:Publish"
        Resource  = "arn:aws:sns:us-east-1:123456789012:eg-test-thing"
      }
    ]
  })
}

# ---------------------------------------------------------------------------
# Test: module creates the policy when enabled (the default)
# ---------------------------------------------------------------------------
run "creates_when_enabled" {
  command = plan

  assert {
    condition     = length(aws_sns_topic_policy.this) == 1
    error_message = "Exactly one aws_sns_topic_policy should be planned when enabled."
  }

  assert {
    condition     = aws_sns_topic_policy.this[0].arn == "arn:aws:sns:us-east-1:123456789012:eg-test-thing"
    error_message = "Policy should attach to the provided topic_arn."
  }

  assert {
    condition     = output.enabled == true
    error_message = "The enabled output should be true when the module is enabled."
  }
}

# ---------------------------------------------------------------------------
# Test: module creates nothing when disabled
# ---------------------------------------------------------------------------
run "disabled_creates_nothing" {
  command = plan

  variables {
    enabled = false
  }

  assert {
    condition     = length(aws_sns_topic_policy.this) == 0
    error_message = "No aws_sns_topic_policy should be planned when enabled = false."
  }

  assert {
    condition     = output.enabled == false
    error_message = "The enabled output should be false when the module is disabled."
  }
}
