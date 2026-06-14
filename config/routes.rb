Rails.application.routes.draw do
  mount Rswag::Ui::Engine => '/api-docs'
  mount Rswag::Api::Engine => '/api-docs'
  namespace :api do
    namespace :v1 do
      resources :task_templates, only: [ :index, :show, :create, :update, :destroy ] do
        collection do
          get :instances
        end

        # Явно прописываем, что и POST, и PATCH принимают :date в URL
        match "task_instances/:date",
              to: "task_instances#create",
              via: [ :post, :patch, :put ],
              constraints: { date: /\d{4}-\d{2}-\d{2}/ }
      end
    end
  end
end
