class CredentialsController < ApplicationController
  before_action :set_credential, only: %i[ show edit update destroy ]

  # GET /credentials or /credentials.json
  def index
    @credentials = Credential.all
  end

  # GET /credentials/1 or /credentials/1.json
  def show
  end

  # GET /credentials/new
  def new
    @credential = Credential.new
  end

  # GET /credentials/1/edit
  def edit
  end

  # POST /credentials or /credentials.json
  def create
    @credential = Credential.new(credential_params)

    respond_to do |format|
      if @credential.save
        format.html { redirect_to @credential, notice: "Credential was successfully created." }
        format.json { render :show, status: :created, location: @credential }
      else
        format.html { render :new, status: :unprocessable_content }
        format.json { render json: @credential.errors, status: :unprocessable_content }
      end
    end
  end

  # PATCH/PUT /credentials/1 or /credentials/1.json
  def update
    respond_to do |format|
      if @credential.update(credential_params)
        format.html { redirect_to @credential, notice: "Credential was successfully updated.", status: :see_other }
        format.json { render :show, status: :ok, location: @credential }
      else
        format.html { render :edit, status: :unprocessable_content }
        format.json { render json: @credential.errors, status: :unprocessable_content }
      end
    end
  end

  # DELETE /credentials/1 or /credentials/1.json
  def destroy
    @credential.destroy!

    respond_to do |format|
      format.html { redirect_to credentials_path, notice: "Credential was successfully destroyed.", status: :see_other }
      format.json { head :no_content }
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_credential
      @credential = Credential.find(params[:id])
    end

    # Only allow a list of trusted parameters through.
    def credential_params
      params.require(:credential).permit(:name, :username, :password, :api_token, :ssh_key, :credential_type, :use_ssl)
    end
end
