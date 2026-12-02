defmodule TulistaWeb.PageController do
  use TulistaWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
