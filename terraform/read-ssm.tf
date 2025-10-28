data "aws_ssm_parameter" "frontend_ami" {
  name = "custom-amis/reviews-app/frontend-ami-id"
}

resource "aws_launch_template" "frontend" {
  name_prefix   = "frontend-"
  image_id      = data.aws_ssm_parameter.frontend_ami.value
  instance_type = "t3.micro"
}
