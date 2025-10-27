Rails.application.routes.draw do
  resources :apolices, only: [:index, :show, :create] do
    post 'cancelar', on: :member

    resources :endossos, only: [:index, :show, :create] do
      post 'cancelar', on: :member
    end
  end

  resources :endossos, only: [:show]
end
