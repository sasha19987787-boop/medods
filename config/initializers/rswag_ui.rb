Rswag::Ui.configure do |c|
  # Указываем относительный URL к нашему созданному JSON-файлу
  c.openapi_endpoint "/api-docs/v1/swagger.json", "API V1 Docs"
end
