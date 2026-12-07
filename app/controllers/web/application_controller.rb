# frozen_string_literal: true

class Web::ApplicationController < ApplicationController
  include AuthConcern

  private

  def github_client
    @github_client ||= ApplicationContainer[:github_client].new(
      access_token: current_user.token,
      auto_paginate: true
    )
  end
end
