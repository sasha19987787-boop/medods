# spec/swagger_helper.rb
require 'rails_helper'

RSpec.configure do |config|
  # Указываем корневую папку, куда будет компилироваться JSON-документация
  config.openapi_root = Rails.root.join('swagger').to_s

  # Описываем общие метаданные для Swagger UI
  config.openapi_specs = {
    'v1/swagger.json' => {
      openapi: '3.0.1',
      info: {
        title: 'МИС Трекер Задач Персонала API',
        version: 'v1',
        description: 'Интерактивная документация медицинского трекера'
      },
      paths: {},
      servers: [
        {
          url: 'http://{defaultHost}',
          variables: {
            defaultHost: {
              default: 'localhost:3000'
            }
          }
        }
      ]
    }
  }

  # Формат вывода документации
  config.openapi_format = :json
end
