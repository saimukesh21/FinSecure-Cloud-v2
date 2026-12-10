
locals {
  load_balancer_controller_oidc_issuer = aws_eks_cluster.this.identity[0].oidc[0].issuer
  load_balancer_controller_oidc_host   = replace(local.load_balancer_controller_oidc_issuer, "https://", "")
  load_balancer_controller_role_name   = "${local.cluster_name}-aws-load-balancer-controller"
}

resource "aws_iam_policy" "load_balancer_controller" {
  name        = "${local.cluster_name}-AWSLoadBalancerControllerIAMPolicy"
  description = "IAM policy for AWS Load Balancer Controller v3.7.1"
  policy      = file("${path.module}/aws-load-balancer-controller-iam-policy-v3.7.1.json")
}

resource "aws_iam_role" "load_balancer_controller" {
  name = local.load_balancer_controller_role_name

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Federated = "arn:aws:iam::615609072851:oidc-provider/${local.load_balancer_controller_oidc_host}"
      }
      Action = "sts:AssumeRoleWithWebIdentity"
      Condition = {
        StringEquals = {
          "${local.load_balancer_controller_oidc_host}:aud" = "sts.amazonaws.com"
          "${local.load_balancer_controller_oidc_host}:sub" = "system:serviceaccount:kube-system:aws-load-balancer-controller"
        }
      }
    }]
  })

  tags = {
    Name = local.load_balancer_controller_role_name
  }
}

resource "aws_iam_role_policy_attachment" "load_balancer_controller" {
  role       = aws_iam_role.load_balancer_controller.name
  policy_arn = aws_iam_policy.load_balancer_controller.arn
}
