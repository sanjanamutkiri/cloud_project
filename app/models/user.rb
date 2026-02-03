# frozen_string_literal: true

class User < ApplicationRecord
  # Bcrypt password hashing
  has_secure_password

  # Validations
  validates :email, presence: true,
                    uniqueness: { case_sensitive: false },
                    format: { with: URI::MailTo::EMAIL_REGEXP, message: 'must be a valid email address' }

  validates :username, presence: true,
                       uniqueness: { case_sensitive: false },
                       length: { minimum: 3, message: 'must be at least 3 characters long' }

  validates :password, length: { minimum: 8, message: 'must be at least 8 characters long' },
                       format: {
                         with: /\A(?=.*[A-Z])(?=.*\d)(?=.*[!@#$%^&*(),.?":{}|<>]).+\z/,
                         message: 'must include at least one uppercase letter, one number, and one special symbol'
                       },
                       if: :password_digest_changed?

  # Callbacks
  before_save :downcase_email

  private

  # Normalize email to lowercase
  def downcase_email
    self.email = email.downcase if email.present?
  end
end
