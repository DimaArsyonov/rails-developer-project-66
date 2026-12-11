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
      subject: I18n.t(
        'check_mailer.failed_check.subject',
        repository: @repository.full_name
      )
    )
  end
end
