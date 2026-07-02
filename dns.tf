data "cloudflare_zone" "main" {
  filter = {
    name = "fabriciolr.online"
  }
}

data "kubernetes_service_v1" "ingress_nginx" {
  metadata {
    name      = "ingress-nginx-controller"
    namespace = "ingress-nginx"
  }
  
  depends_on = [helm_release.ingress_nginx]
}

resource "cloudflare_dns_record" "individual_clients" {
  for_each = toset(var.clients)

  zone_id = data.cloudflare_zone.main.id
  name    = each.key
  type    = "CNAME"
  content = data.kubernetes_service_v1.ingress_nginx.status[0].load_balancer[0].ingress[0].hostname
  proxied = true
  ttl     = 1
}