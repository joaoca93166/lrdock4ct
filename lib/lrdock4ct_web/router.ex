defmodule Lrdock4ctWeb.Router do

  use Lrdock4ctWeb, :router

  import Phoenix.VerifiedRoutes

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {Lrdock4ctWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers

    plug Lrdock4ctWeb.Plugs.FetchCurrentUser
  end


  pipeline :api do
    plug :accepts, ["json"]
  end



  scope "/", Lrdock4ctWeb do
    pipe_through :browser

    get "/", HomePageController, :index
    post "/search", HomePageController, :search
    get "/contacts", ContactsPageController, :new
    get "/faqs", FaqsPageController, :new

    live_session :app do
      # Público
      live "/resources", PublicResourcesLive
      live "/resources/new", PublicResourcesFormLive, :new
      live "/resources/:id", LearningResourceLive

      # Admin (autenticação tratada no on_mount de cada LiveView)
      live "/admin/dashboard", AdminDashboardLive
      live "/admin/dashboard/concepts", AdminDashboards.AdminConceptsLive, :index
      live "/admin/dashboard/relations", AdminDashboards.AdminRelationsLive, :index
      live "/admin/dashboard/triples", AdminDashboards.AdminTriplesLive, :index
      live "/admin/dashboard/languages", AdminDashboards.AdminLanguagesLive, :index
      live "/admin/dashboard/courses", AdminDashboards.AdminCoursesLive, :index
      live "/admin/dashboard/categories", AdminDashboards.AdminCategoriesLive, :index
      live "/admin/dashboard/individuals", AdminDashboards.AdminScholaryearsLive, :index
      live "/admin/resources/:id/edit", PublicResourcesFormLive, :edit
    end
  end


  scope "/admin", Lrdock4ctWeb do
    pipe_through :browser

    get  "/login",  LoginController, :new
    post "/login",  LoginController, :create
    get "/signin", SigninController, :new
    post "/signin", SigninController, :create
    delete "/logout", LoginController, :delete
  end

  # Enable LiveDashboard and Swoosh mailbox preview in development
  if Application.compile_env(:lrdock4ct, :dev_routes) do
    # If you want to use the LiveDashboard in production, you should put
    # it behind authentication and allow only admins to access it.
    # If your application does not have an admins-only section yet,
    # you can use Plug.BasicAuth to set up some basic authentication
    # as long as you are also using SSL (which you should anyway).
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through :browser

      live_dashboard "/dashboard", metrics: Lrdock4ctWeb.Telemetry
      forward "/mailbox", Plug.Swoosh.MailboxPreview
    end
  end
end
