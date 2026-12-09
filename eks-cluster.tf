
module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "21.30.2"

  name               = local.name
  kubernetes_version = "1.35"

  # Cluster API access
  endpoint_public_access  = true
  endpoint_private_access = true

  enable_cluster_creator_admin_permissions = true

  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.private_subnets

  # EKS managed add-ons
  addons = {
    vpc-cni = {
      most_recent    = true
      before_compute = true
    }

    kube-proxy = {
      most_recent = true
    }

    coredns = {
      most_recent = true
    }
  }

  # Managed worker nodes
  eks_managed_node_groups = {
    nedi-eks-cluster = {
      name = "nedi-eks-nodes"

      ami_type       = "AL2023_x86_64_STANDARD"
      instance_types = ["t3.medium"]
      capacity_type  = "ON_DEMAND"

      min_size     = 1
      max_size     = 3
      desired_size = 2

      # Node group IAM role
      iam_role_name = "eks-node-group-role"
    }
  }

  tags = {
    Environment = "dev"
    Terraform   = "true"
  }
}
