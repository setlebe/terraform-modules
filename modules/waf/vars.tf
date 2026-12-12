variable "name" {
  description = "name of WAF"
  default     = "alb-waf"
}
variable "scope" {
  description = "scope of WAF, use 'CLOUDFRONT' for CloudFront distributions"
  default     = "REGIONAL"
  validation {
    condition     = var.scope == "REGIONAL" || var.scope == "CLOUDFRONT"
    error_message = "scope must be REGIONAL or CLOUDFRONT"
  }
}
variable "lb_arns" {
  type        = set(string)
  description = "ARN of ALBs to associate with WAF"
  default     = []
}

variable "env" {
  description = "optional environment"
  default     = ""
}

variable "ratelimit_rules" {
  description = "ratelimiting rules"
  type = list(object({
    name              = string
    limit             = number
    priority          = number
    exclude_ip_ranges = optional(list(string))
    block             = bool
    # 60, 120, 300 or 600 seconds
    evaluation_window_sec = optional(number, 300)
    # Aggregate on a client IP header instead of the source IP, e.g. behind a proxy or an API
    # Gateway VPC link. fallback_behavior is MATCH or NO_MATCH.
    forwarded_ip_config = optional(object({
      header_name       = string
      fallback_behavior = string
    }))
    # Only count requests whose URI path matches this regex (e.g. "^/api/v1/login$")
    uri_path_regex = optional(string)
    # Only count requests with this HTTP method (e.g. "GET")
    http_method = optional(string)
  }))
  default = []

  validation {
    condition     = alltrue([for r in var.ratelimit_rules : contains([60, 120, 300, 600], r.evaluation_window_sec)])
    error_message = "evaluation_window_sec must be 60, 120, 300 or 600"
  }
}
variable "managed_rules" {
  description = "managed rules"
  type = list(object({
    name                     = string
    priority                 = number
    managed_rule_name        = string
    managed_rule_vendor_name = string
    block                    = bool
    exclude_ip_ranges        = optional(list(string))
    blocking_rules           = optional(list(string))
    allowing_rules           = optional(list(string))
    counting_rules           = optional(list(string))
    allowing_uri_path_regex =  optional(list(string))
  }))
  default = []
}
variable "regex_match_rules" {
  type = list(object({
    name       = string
    priority   = number
    action     = string # "count" or "block"
    statement  = any
    rule_label = optional(list(string), null)
  }))
  default = []
}
variable "geo_match_rules" {
  type = list(object({
    name       = string
    priority   = number
    action     = string # "count" or "block"
    statement  = any
    rule_label = optional(list(string), null)
  }))
  default = []

}
variable "rule_group_reference_rules" {
  type = list(object({
    name       = string
    priority   = number
    block      = bool
    statement  = any
    rule_label = optional(list(string), null)
  }))
  default = []

}
