output "user_names" {
  value = aws_iam_user.users[*].name
}

output "group_name" {
  value = aws_iam_group.group.name
}