class HomeController < ApplicationController
  def index
    if params[:new].blank? && cookies.signed[:challenge_token].present?
      existing = Challenge.find_by(token: cookies.signed[:challenge_token])
      if existing.present?
        redirect_to challenge_path(existing)
        return
      end
    end
  end
end