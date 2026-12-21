# SNS topic for ShopNest alerts
resource "aws_sns_topic" "shopnest_alerts" {
  name = "shopnest-alerts"
}

# Email notifications
resource "aws_sns_topic_subscription" "email" {
  topic_arn = aws_sns_topic.shopnest_alerts.arn
  protocol  = "email"
  endpoint  = var.alert_email
}

# ALB unhealthy target alarm
resource "aws_cloudwatch_metric_alarm" "unhealthy_targets" {
  alarm_name          = "shopnest-unhealthy-targets"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 1
  metric_name         = "UnHealthyHostCount"
  namespace           = "AWS/ApplicationELB"
  period              = 60
  statistic           = "Maximum"
  threshold           = 1
  treat_missing_data  = "notBreaching"

  dimensions = {
    LoadBalancer = aws_lb.shopnest.arn_suffix
    TargetGroup  = aws_lb_target_group.shopnest.arn_suffix
  }

  alarm_actions = [aws_sns_topic.shopnest_alerts.arn]
}

# HTTP 5XX alarm
resource "aws_cloudwatch_metric_alarm" "http_5xx" {
  alarm_name          = "shopnest-http-5xx"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 1
  metric_name         = "HTTPCode_Target_5XX_Count"
  namespace           = "AWS/ApplicationELB"
  period              = 300
  statistic           = "Sum"
  threshold           = 5
  treat_missing_data  = "notBreaching"

  dimensions = {
    LoadBalancer = aws_lb.shopnest.arn_suffix
    TargetGroup  = aws_lb_target_group.shopnest.arn_suffix
  }

  alarm_actions = [aws_sns_topic.shopnest_alerts.arn]
}

# Detect IDOR probes in application logs
resource "aws_cloudwatch_log_metric_filter" "idor" {
  name           = "shopnest-idor-probe"
  log_group_name = aws_cloudwatch_log_group.shopnest.name

  pattern = "{ $.event = \"idor_probe\" }"

  metric_transformation {
    name      = "IDORProbeCount"
    namespace = "ShopNest/Security"
    value     = "1"
  }
}

# IDOR alarm: 20 probes within 5 minutes
resource "aws_cloudwatch_metric_alarm" "idor" {
  alarm_name          = "shopnest-idor-alert"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 1
  metric_name         = "IDORProbeCount"
  namespace           = "ShopNest/Security"
  period              = 300
  statistic           = "Sum"
  threshold           = 20
  treat_missing_data  = "notBreaching"

  alarm_actions = [aws_sns_topic.shopnest_alerts.arn]
}
