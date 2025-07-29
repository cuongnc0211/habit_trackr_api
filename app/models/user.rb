# fronzen string

class User < ApplicationRecord
  has_secure_password

  VALID_EMAIL_REGEX = URI::MailTo::EMAIL_REGEXP

  validates :email, presence: true, uniqueness: { case_sensitive: false },
    format: { with: VALID_EMAIL_REGEX, message: "is not a valid email" }

  validates :password, presence: true
end
