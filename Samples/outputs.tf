output "all_vpc_outputs" {
  value = {
    for k, v in module.vpc : k => v
  }
}

output "all_alb_outputs" {
  value = {
    for k, v in module.alb : k => v
  }
}
