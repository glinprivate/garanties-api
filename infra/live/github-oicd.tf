resource "aws_iam_openid_connect_provider" "github" {
  url            = "https://token.actions.githubusercontent.com"
  client_id_list = ["sts.amazonaws.com"]
}

data "aws_iam_policy_document" "trust" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]
    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
    }
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }
    # seule la branche main de CE repo peut endosser le rôle.
    # Format "immuable" de GitHub (repos récents) : owner@owner_id/repo@repo_id.
    # Les ID ne changent jamais, même si le repo est renommé, transféré ou recréé sous le même nom.
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values   = ["repo:glinprivate@52835883/garanties-api@1471497196:ref:refs/heads/main"]
    }
  }
}

resource "aws_iam_role" "ci_push" {
  name               = "github-ecr-push"
  assume_role_policy = data.aws_iam_policy_document.trust.json
}

data "aws_iam_policy_document" "push" {
  statement {
    actions   = ["ecr:GetAuthorizationToken"] # cette action ne se limite pas à un dépôt
    resources = ["*"]
  }
  statement {
    actions = [
      "ecr:BatchCheckLayerAvailability", "ecr:InitiateLayerUpload",
      "ecr:UploadLayerPart", "ecr:CompleteLayerUpload",
      "ecr:PutImage", "ecr:BatchGetImage",
    ]
    resources = [aws_ecr_repository.app.arn] # push uniquement vers CE dépôt
  }
}

resource "aws_iam_role_policy" "push" {
  role   = aws_iam_role.ci_push.id
  policy = data.aws_iam_policy_document.push.json
}
