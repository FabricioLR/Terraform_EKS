resource "local_file" "efs_json_inventory" {
  filename = "${path.module}/efs-inventory.json"
  
  content = jsonencode({
    file_system_id = aws_efs_file_system.main.id
    clients = { 
      for k, v in aws_efs_access_point.client_storage : k => {
        access_point_id = v.id
      }
    }
  })
}