resource "aws_security_group" "efs" {
  name        = "eks-efs-sg"
  description = "Allow EKS worker nodes to communicate with EFS"
  vpc_id      = module.vpc.vpc_id

  ingress {
    from_port   = 2049
    to_port     = 2049
    protocol    = "tcp"
    cidr_blocks = [module.vpc.vpc_cidr_block] 
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "eks-efs-sg"
  }
}

resource "aws_efs_file_system" "main" {
  creation_token = "eks-shared-storage"
  encrypted      = true

  performance_mode = "generalPurpose"
  throughput_mode  = "bursting"

  tags = {
    Name = "eks-client-shared-storage"
  }
}

resource "aws_efs_mount_target" "main" {
  count           = length(module.vpc.private_subnets)
  file_system_id  = aws_efs_file_system.main.id
  subnet_id       = module.vpc.private_subnets[count.index]
  security_groups = [aws_security_group.efs.id]
}

variable "clients" {
  type    = list(string)
  default = ["client1", "client2"]
}

resource "aws_efs_access_point" "client_storage" {
  for_each       = toset(var.clients)
  file_system_id = aws_efs_file_system.main.id

  posix_user {
    uid = 82
    gid = 82
  }

  root_directory {
    path = "/${each.key}"
    
    creation_info {
      owner_uid   = 82
      owner_gid   = 82
      permissions = "770"
    }
  }

  tags = {
    Name = "${each.key}-efs-access-point"
  }
}

output "client_access_point_ids" {
  value = { for k, v in aws_efs_access_point.client_storage : k => v.id }
}