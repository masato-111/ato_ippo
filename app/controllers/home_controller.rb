class HomeController < ApplicationController
  allow_unauthenticated_access

  def index
    @opportunities = Opportunity.search.includes(:provider).limit(3)
  end
end
