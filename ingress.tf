resource "kubernetes_namespace" "ingress_nginx" {
  metadata {
    name = "ingress-nginx"
  }
}

resource "helm_release" "ingress_nginx" {
  name       = "ingress-nginx"
  repository = "https://kubernetes.github.io/ingress-nginx"
  chart      = "ingress-nginx"
  version    = "4.11.0"

  namespace        = kubernetes_namespace.ingress_nginx.metadata[0].name
  create_namespace = false

  set = [
    {
        name  = "controller.service.annotations.service\\.beta\\.kubernetes\\.io/aws-load-balancer-type"
        value = "nlb"
    },
    {
        name  = "controller.service.annotations.service\\.beta\\.kubernetes\\.io/aws-load-balancer-backend-protocol"
        value = "tcp"
    },
    {
        name  = "controller.watchIngressWithoutClass"
        value = "true"
    }
  ]
}

output "ingress_load_balancer_hostname" {
  value       = jsonencode(helm_release.ingress_nginx.metadata)
  description = "Metadata containing the state of the deployed helm chart"
}