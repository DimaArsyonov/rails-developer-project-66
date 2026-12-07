# frozen_string_literal: true

class CheckMailer < ApplicationMailer
  default from: 'notifications@example.com'

  def failed_check(check)
    @check = check
    @repository = check.repository
    @user = @repository.user

    @check_url = Rails.application.routes.url_helpers.repository_check_url(
      @repository,
      @check,
      protocol: 'https'
    )

    mail(
      to: @user.email,
      subject: "Проверка репозитория #{@repository.full_name} не пройдена"
    )
  end
end
