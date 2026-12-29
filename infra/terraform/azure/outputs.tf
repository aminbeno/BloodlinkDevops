output "resource_group_name" {
  value = azurerm_resource_group.bloodlink.name
}

output "web_image" {
  value = azurerm_container_app.web.template[0].container[0].image
}
