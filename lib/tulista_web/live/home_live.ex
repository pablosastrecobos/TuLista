defmodule TulistaWeb.HomeLive do
  use TulistaWeb, :live_view
  alias Tulista.{Compras, Cuentas}

  @impl true
  def mount(_params, _session, socket) do
    usuario = socket.assigns.usuario_actual
    listas = Compras.listar_listas_de_usuario(usuario.id)

    {:ok,
     assign(socket,
       page_title: "Mis Listas - TULISTA.SASTRE.DEV",
       custom_css: "/assets/css/home.css",
       listas: listas,
       modal_abierto: nil,
       error_codigo: nil
     )}
  end

  @impl true
  def handle_event("abrir_modal", %{"modal" => modal}, socket) do
    {:noreply, assign(socket, modal_abierto: modal, error_codigo: nil)}
  end

  @impl true
  def handle_event("cerrar_modal", _params, socket) do
    {:noreply, assign(socket, modal_abierto: nil, error_codigo: nil)}
  end

  @impl true
  def handle_event("crear_lista", %{"nombre" => nombre, "icono" => icono}, socket) do
    usuario = socket.assigns.usuario_actual

    case Compras.crear_lista(usuario, %{nombre: nombre, icono: icono}) do
      {:ok, lista} ->
        codigo_url = String.trim_leading(lista.codigo_invitacion, "#")
        {:noreply, push_navigate(socket, to: ~p"/lista/#{codigo_url}")}

      {:error, _} ->
        {:noreply, socket}
    end
  end

  @impl true
  def handle_event("unirse_lista", %{"codigo" => codigo}, socket) do
    usuario = socket.assigns.usuario_actual

    case Compras.obtener_lista_por_codigo(codigo) do
      nil ->
        {:noreply, assign(socket, error_codigo: "No existe ninguna lista con ese código.")}

      lista ->
        Compras.unirse_a_lista(usuario.id, lista.id)
        codigo_url = String.trim_leading(lista.codigo_invitacion, "#")
        {:noreply, push_navigate(socket, to: ~p"/lista/#{codigo_url}")}
    end
  end

  @impl true
  def handle_event("guardar_perfil", %{"nombre" => nombre, "color" => color}, socket) do
    usuario = socket.assigns.usuario_actual

    case Cuentas.actualizar_usuario(usuario, %{nombre: nombre, color: color}) do
      {:ok, usuario_actualizado} ->
        listas = Compras.listar_listas_de_usuario(usuario_actualizado.id)

        {:noreply,
         assign(socket,
           usuario_actual: usuario_actualizado,
           listas: listas,
           modal_abierto: nil
         )}

      {:error, _} ->
        {:noreply, socket}
    end
  end

  @impl true
  def render(assigns) do
    ~H"""
    <header class="header">
      <.link navigate={~p"/"} class="logo">
        <span class="green">TULISTA</span>.SASTRE.DEV
      </.link>

      <div class="header-actions">
        <button type="button" class="btn-secondary" phx-click="abrir_modal" phx-value-modal="join" title="Unirse con un código">
          <span class="hash">#</span> <span class="btn-text">Unirse con código</span>
        </button>
        <button type="button" class="user-profile" phx-click="abrir_modal" phx-value-modal="profile" title="Editar tu nombre y color">
          <span class="avatar">{String.first(@usuario_actual.nombre) |> String.upcase()}</span>
          <span class="user-name">{@usuario_actual.nombre}</span>
        </button>
      </div>
    </header>

    <main class="dashboard">
      <div class="dashboard-top">
        <div>
          <div class="live-status">
            <span class="pulse-dot"></span>
            Sincronización activa
          </div>
          <h1>Mis listas de la compra</h1>
        </div>

        <button type="button" class="btn-primary" phx-click="abrir_modal" phx-value-modal="new-list">
          <span>+</span> Nueva lista
        </button>
      </div>

      <section class="lists-grid">
        <%= for lista <- @listas do %>
          <% total = length(lista.productos) %>
          <% completados = Enum.count(lista.productos, & &1.completado) %>
          <% porcentaje = if total > 0, do: round(completados / total * 100), else: 0 %>
          <% esta_completada = total > 0 and total == completados %>
          <% codigo_url = String.trim_leading(lista.codigo_invitacion, "#") %>

          <.link navigate={~p"/lista/#{codigo_url}"} class={["list-card", esta_completada && "completed"]}>
            <div class="card-header">
              <span class="list-icon">{lista.icono}</span>
              <%= cond do %>
                <% esta_completada -> %>
                  <span class="badge-done">✓ Completada</span>
                <% length(lista.usuarios) > 1 -> %>
                  <span class="badge-live"><span class="pulse-dot"></span> En vivo</span>
                <% true -> %>
                  <span class="badge-shared">{lista.codigo_invitacion}</span>
              <% end %>
            </div>

            <h2 class="list-title">{lista.nombre}</h2>
            <p class="list-meta">Código: {lista.codigo_invitacion}</p>

            <div class="progress-section">
              <div class="progress-info">
                <span>Progreso</span>
                <span class="progress-count">{completados} / {total} productos</span>
              </div>
              <div class="progress-bar">
                <div class="progress-fill" style={"width: #{porcentaje}%;"}></div>
              </div>
            </div>

            <div class="card-footer">
              <div class="members">
                <%= for miembro <- lista.usuarios do %>
                  <span class={["member-pill", miembro.color]} title={miembro.nombre}>
                    {String.first(miembro.nombre) |> String.upcase()}
                  </span>
                <% end %>
              </div>
              <span class="open-link">Abrir lista →</span>
            </div>
          </.link>
        <% end %>

        <button type="button" class="new-list-card" phx-click="abrir_modal" phx-value-modal="new-list">
          <div class="plus-circle">+</div>
          <h3>Crear nueva lista</h3>
          <p>Empieza una lista desde cero y compártela con un enlace</p>
        </button>
      </section>
    </main>

    <!-- MODAL 1: Crear nueva lista -->
    <%= if @modal_abierto == "new-list" do %>
      <dialog class="modal" open phx-window-keydown="cerrar_modal" phx-key="Escape">
        <form phx-submit="crear_lista" class="modal-box">
          <div class="modal-header">
            <h2>Nueva lista de la compra</h2>
            <button type="button" class="modal-close" phx-click="cerrar_modal">✕</button>
          </div>
          <p class="modal-desc">Elige un icono y un nombre. Se generará un código único para compartirla.</p>

          <div class="form-group">
            <label>Icono</label>
            <div class="emoji-picker">
              <%= for emoji <- ~w(🛒 🍕 🧹 💊 ✈️ 🎁) do %>
                <label class="emoji-option">
                  <input type="radio" name="icono" value={emoji} checked={emoji == "🛒"} />
                  <span>{emoji}</span>
                </label>
              <% end %>
            </div>
          </div>

          <div class="form-group">
            <label for="list-name">Nombre de la lista</label>
            <input type="text" id="list-name" name="nombre" class="input-field" placeholder="Ej. Compra Mercadona, Barbacoa..." required autofocus />
          </div>

          <div class="modal-actions">
            <button type="button" class="btn-secondary" phx-click="cerrar_modal">Cancelar</button>
            <button type="submit" class="btn-primary">Crear y abrir →</button>
          </div>
        </form>
      </dialog>
    <% end %>

    <!-- MODAL 2: Unirse con código -->
    <%= if @modal_abierto == "join" do %>
      <dialog class="modal" open phx-window-keydown="cerrar_modal" phx-key="Escape">
        <form phx-submit="unirse_lista" class="modal-box">
          <div class="modal-header">
            <h2>Unirse a una lista</h2>
            <button type="button" class="modal-close" phx-click="cerrar_modal">✕</button>
          </div>
          <p class="modal-desc">Introduce el código de 6 caracteres que han compartido contigo.</p>

          <div class="form-group">
            <label for="invite-code">Código de invitación</label>
            <input type="text" id="invite-code" name="codigo" class="input-field code-input" placeholder="Ej. X8K-92P" maxlength="7" required autofocus />
            <%= if @error_codigo do %>
              <p style="color: #ef4444; font-size: 13px; margin-top: 8px; font-weight: 600;">{@error_codigo}</p>
            <% end %>
          </div>

          <div class="modal-actions">
            <button type="button" class="btn-secondary" phx-click="cerrar_modal">Cancelar</button>
            <button type="submit" class="btn-primary">Entrar a la lista →</button>
          </div>
        </form>
      </dialog>
    <% end %>

    <!-- MODAL 3: Tu perfil -->
    <%= if @modal_abierto == "profile" do %>
      <dialog class="modal" open phx-window-keydown="cerrar_modal" phx-key="Escape">
        <form phx-submit="guardar_perfil" class="modal-box">
          <div class="modal-header">
            <h2>Tu perfil en este navegador</h2>
            <button type="button" class="modal-close" phx-click="cerrar_modal">✕</button>
          </div>
          <p class="modal-desc">Sin contraseñas. Tu nombre y color se guardan en una cookie de sesión para identificarte al añadir productos.</p>

          <div class="form-group">
            <label for="profile-name">Tu nombre o alias</label>
            <input type="text" id="profile-name" name="nombre" class="input-field" value={@usuario_actual.nombre} maxlength="20" required autofocus />
          </div>

          <div class="form-group">
            <label>Color de etiqueta</label>
            <div class="color-picker">
              <%= for {clase, texto} <- [{"tag-green", "Verde"}, {"tag-blue", "Azul"}, {"tag-amber", "Ámbar"}, {"tag-purple", "Morado"}] do %>
                <label class={["color-option", clase]}>
                  <input type="radio" name="color" value={clase} checked={@usuario_actual.color == clase} />
                  <span>{texto}</span>
                </label>
              <% end %>
            </div>
          </div>

          <div class="modal-actions">
            <button type="button" class="btn-secondary" phx-click="cerrar_modal">Cancelar</button>
            <button type="submit" class="btn-primary">Guardar perfil</button>
          </div>
        </form>
      </dialog>
    <% end %>
    """
  end
end
