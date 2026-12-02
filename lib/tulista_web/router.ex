defmodule TulistaWeb.Router do
  use TulistaWeb, :router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {TulistaWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
    plug TulistaWeb.Plugs.CargarUsuario
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/", TulistaWeb do
    pipe_through :browser

    get "/", PageController, :home

    live_session :default, on_mount: [{TulistaWeb.UsuarioAuth, :cargar_usuario}] do
      live "/listas", HomeLive
      live "/lista/:codigo", ListaLive
    end
  end

  # Other scopes may use custom stacks.
  # scope "/api", TulistaWeb do
  #   pipe_through :api
  # end

  # Enable LiveDashboard and Swoosh mailbox preview in development
  if Application.compile_env(:tulista, :dev_routes) do
    # If you want to use the LiveDashboard in production, you should put
    # it behind authentication and allow only admins to access it.
    # If your application does not have an admins-only section yet,
    # you can use Plug.BasicAuth to set up some basic authentication
    # as long as you are also using SSL (which you should anyway).
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through :browser

      live_dashboard "/dashboard", metrics: TulistaWeb.Telemetry
      forward "/mailbox", Plug.Swoosh.MailboxPreview
    end
  end
end
