module JsonHelpers
  def json_response
    JSON.parse(response.body, symbolize_names: true)
  end
end

# Автоматически подключаем хелпер только для request-тестов при вызове require
RSpec.configure do |config|
  config.include JsonHelpers, type: :request
end
