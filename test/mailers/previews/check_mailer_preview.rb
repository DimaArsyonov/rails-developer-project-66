# frozen_string_literal: true

# Preview all emails at http://localhost:3000/rails/mailers/check_mailer
class CheckMailerPreview < ActionMailer::Preview
  # Preview this email at http://localhost:3000/rails/mailers/check_mailer/failed_check
  delegate :failed_check, to: :CheckMailer
end
