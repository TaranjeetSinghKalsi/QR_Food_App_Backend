Rails.application.routes.draw do
  mount ActionCable.server => '/cable'
  resources :restaurants, only: [:create] do
    post 'login', on: :collection
    post 'create', on: :collection
    delete 'destroy', on: :collection
    resources :menu_items, only: [:index, :create]
    resources :orders, only: [:index, :update] # Fetch orders for a restaurant
  end

  resources :orders, only: [:create], defaults: { format: :json }
end
