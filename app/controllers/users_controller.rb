class UsersController < ApplicationController
  rate_limit to: 10, within: 3.minutes, only: :create, with: -> { redirect_to signup_path, alert: "Too many attempts. Please try again in a few minutes." }

  def new
    @user = User.new
  end

  def create
    @user = User.new(params.require(:user).permit(:name, :email, :password, :password_confirmation))
    if @user.save
      log_in(@user)
      redirect_to root_path, notice: "Welcome to Fieldwork, #{@user.name}!"
    else
      render :new, status: :unprocessable_entity
    end
  end
end
