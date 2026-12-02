defmodule TulistaWeb.ListaLive do
  use TulistaWeb, :live_view
  alias Tulista.Compras
  alias TulistaWeb.Presence

  @impl true
  def mount(%{"codigo" => codigo}, _session, socket) do
    usuario = socket.assigns.usuario_actual

    case Compras.obtener_lista_por_codigo(codigo) do
      nil ->
        {:ok,
         socket
         |> put_flash(:error, "No hemos encontrado esa lista.")
         |> push_navigate(to: ~p"/listas")}

      lista ->
        # Aseguramos que el usuario queda vinculado a la lista si entró por enlace directo
        Compras.unirse_a_lista(usuario.id, lista.id)
        lista = Compras.obtener_lista_por_codigo(codigo)
        topic = "lista:#{lista.id}"

        if connected?(socket) do
          Compras.suscribirse_a_lista(lista.id)

          {:ok, _} =
            Presence.track(self(), topic, usuario.id, %{
              nombre: usuario.nombre,
              color: usuario.color
            })
        end

        online_ids = Presence.list(topic) |> Map.keys() |> MapSet.new()

        {:ok,
         assign(socket,
           page_title: "#{lista.nombre} - TULISTA.SASTRE.DEV",
           custom_css: "/assets/css/lista.css",
           lista: lista,
           productos: lista.productos,
           online_ids: online_ids,
           topic: topic,
           nuevo_nombre: "",
           nueva_cantidad: ""
         )}
    end
  end

  # --- EVENTOS DE INTERFAZ ---

  @impl true
  def handle_event("anadir_producto", %{"nombre" => nombre, "cantidad" => cantidad}, socket) do
    nombre_limpio = String.trim(nombre)

    if nombre_limpio != "" do
      Compras.anadir_producto(socket.assigns.lista.id, socket.assigns.usuario_actual.id, %{
        "nombre" => nombre_limpio,
        "cantidad" => String.trim(cantidad)
      })
    end

    {:noreply, assign(socket, nuevo_nombre: "", nueva_cantidad: "")}
  end

  @impl true
  def handle_event("alternar_producto", %{"id" => id}, socket) do
    Compras.alternar_producto(id)
    {:noreply, socket}
  end

  @impl true
  def handle_event("eliminar_producto", %{"id" => id}, socket) do
    Compras.eliminar_producto(id)
    {:noreply, socket}
  end

  @impl true
  def handle_event("limpiar_completados", _params, socket) do
    Compras.limpiar_completados(socket.assigns.lista.id)
    {:noreply, socket}
  end

  # --- MENSAJES EN TIEMPO REAL (PUBSUB Y PRESENCE) ---

  @impl true
  def handle_info({:producto_anadido, producto}, socket) do
    productos = [producto | Enum.reject(socket.assigns.productos, &(&1.id == producto.id))]
    {:noreply, assign(socket, productos: productos)}
  end

  @impl true
  def handle_info({:producto_actualizado, actualizado}, socket) do
    productos =
      Enum.map(socket.assigns.productos, fn p ->
        if p.id == actualizado.id, do: actualizado, else: p
      end)

    {:noreply, assign(socket, productos: productos)}
  end

  @impl true
  def handle_info({:producto_eliminado, id}, socket) do
    productos = Enum.reject(socket.assigns.productos, &(&1.id == id))
    {:noreply, assign(socket, productos: productos)}
  end

  @impl true
  def handle_info(:completados_limpiados, socket) do
    productos = Enum.reject(socket.assigns.productos, & &1.completado)
    {:noreply, assign(socket, productos: productos)}
  end

  @impl true
  def handle_info(%Phoenix.Socket.Broadcast{event: "presence_diff"}, socket) do
    online_ids = Presence.list(socket.assigns.topic) |> Map.keys() |> MapSet.new()
    # Recargamos usuarios por si se acaba de unir alguien nuevo con el código
    lista = Compras.obtener_lista_por_codigo(socket.assigns.lista.codigo_invitacion)
    {:noreply, assign(socket, online_ids: online_ids, lista: lista)}
  end

  # --- RENDER ---

  @impl true
  def render(assigns) do
    pendientes = Enum.reject(assigns.productos, & &1.completado)
    completados = Enum.filter(assigns.productos, & &1.completado)
    total = length(assigns.productos)
    num_completados = length(completados)
    porcentaje = if total == 0, do: 0, else: round(num_completados / total * 100)
    codigo_sin_almohadilla = String.trim_leading(assigns.lista.codigo_invitacion, "#")

    assigns =
      assign(assigns,
        pendientes: pendientes,
        completados: completados,
        total: total,
        num_completados: num_completados,
        porcentaje: porcentaje,
        codigo_sin_almohadilla: codigo_sin_almohadilla
      )

    ~H"""
    <header class="header">
      <.link navigate={~p"/listas"} class="logo">
        <span class="green">TULISTA</span>.SASTRE.DEV
      </.link>

      <div class="header-actions">
        <button
          type="button"
          class="btn-invite"
          id="copy-code-btn"
          onclick={"navigator.clipboard.writeText('#{@codigo_sin_almohadilla}'); this.classList.add('copied'); this.querySelector('.copy-label').innerHTML = '<strong>¡Código copiado!</strong>'; setTimeout(() => { this.classList.remove('copied'); this.querySelector('.copy-label').innerHTML = 'Código: <strong>#{@lista.codigo_invitacion}</strong>'; }, 2000);"}
          title="Copiar código para compartir"
        >
          <span>🔗</span> <span class="copy-label">Código: <strong>{@lista.codigo_invitacion}</strong></span>
        </button>
        <div class="user-profile">
          <span class="avatar">{String.first(@usuario_actual.nombre) |> String.upcase()}</span>
          <span class="user-name">{@usuario_actual.nombre}</span>
        </div>
      </div>
    </header>

    <main class="list-workspace">
      <div class="top-nav">
        <.link navigate={~p"/listas"} class="back-link">← Volver a mis listas</.link>
        <span class="sync-badge">
          <span class="pulse-dot"></span> Conectado en tiempo real
        </span>
      </div>

      <section class="list-container">
        <div class="list-header">
          <div class="title-block">
            <span class="list-emoji">{@lista.icono}</span>
            <div>
              <h1>{@lista.nombre}</h1>
              <p class="list-stats">{@num_completados} de {@total} productos completados</p>
            </div>
          </div>

          <div class="presence-box">
            <span class="presence-label">En esta lista ahora:</span>
            <div class="presence-users">
              <%= for miembro <- @lista.usuarios do %>
                <% online = MapSet.member?(@online_ids, miembro.id) %>
                <div class={["presence-chip", if(online, do: "online", else: "offline")]} title={if online, do: "Conectado ahora", else: "Desconectado"}>
                  <span class={["chip-avatar", miembro.color]}>
                    {String.first(miembro.nombre) |> String.upcase()}
                  </span>
                  <span>
                    {miembro.nombre}{if miembro.id == @usuario_actual.id, do: " (Tú)", else: ""}
                  </span>
                  <%= if online do %>
                    <span class="status-dot"></span>
                  <% end %>
                </div>
              <% end %>
            </div>
          </div>
        </div>

        <div class="progress-bar">
          <div class="progress-fill" style={"width: #{@porcentaje}%;"}></div>
        </div>

        <form class="add-item-form" phx-submit="anadir_producto">
          <input
            type="text"
            name="nombre"
            value={@nuevo_nombre}
            class="input-name"
            placeholder="Añadir producto (ej. Tomates cherry, Aceite de oliva...)"
            required
            autocomplete="off"
          />
          <input
            type="text"
            name="cantidad"
            value={@nueva_cantidad}
            class="input-qty"
            placeholder="Cant. (ej. 2 uds)"
            autocomplete="off"
          />
          <button type="submit" class="btn-add">
            <span>+</span> Añadir
          </button>
        </form>

        <!-- Pendientes -->
        <div class="items-section">
          <h2 class="section-label">Pendientes ({length(@pendientes)})</h2>
          <%= if @pendientes == [] do %>
            <p class="empty-msg">¡Todo comprado! No queda nada pendiente en esta lista.</p>
          <% else %>
            <ul class="items-list">
              <%= for item <- @pendientes do %>
                <li class="item-row">
                  <button type="button" class="check-btn" phx-click="alternar_producto" phx-value-id={item.id} aria-label="Marcar como comprado"></button>
                  <div class="item-details">
                    <span class="item-title">{item.nombre}</span>
                    <%= if item.cantidad && item.cantidad != "" do %>
                      <span class="item-qty">{item.cantidad}</span>
                    <% end %>
                  </div>
                  <%= if item.anadido_por do %>
                    <span class={["added-by", item.anadido_por.color]}>
                      {item.anadido_por.nombre}
                    </span>
                  <% end %>
                  <button type="button" class="delete-btn" phx-click="eliminar_producto" phx-value-id={item.id} title="Eliminar producto">✕</button>
                </li>
              <% end %>
            </ul>
          <% end %>
        </div>

        <!-- En el carrito -->
        <%= if @completados != [] do %>
          <div class="items-section completed-section">
            <div class="section-header">
              <h2 class="section-label">En el carrito ({length(@completados)})</h2>
              <button type="button" class="clear-btn" phx-click="limpiar_completados">Limpiar comprados</button>
            </div>
            <ul class="items-list">
              <%= for item <- @completados do %>
                <li class="item-row checked">
                  <button type="button" class="check-btn checked" phx-click="alternar_producto" phx-value-id={item.id} aria-label="Desmarcar">✓</button>
                  <div class="item-details">
                    <span class="item-title">{item.nombre}</span>
                    <%= if item.cantidad && item.cantidad != "" do %>
                      <span class="item-qty">{item.cantidad}</span>
                    <% end %>
                  </div>
                  <%= if item.anadido_por do %>
                    <span class={["added-by", item.anadido_por.color]}>
                      {item.anadido_por.nombre}
                    </span>
                  <% end %>
                  <button type="button" class="delete-btn" phx-click="eliminar_producto" phx-value-id={item.id} title="Eliminar producto">✕</button>
                </li>
              <% end %>
            </ul>
          </div>
        <% end %>
      </section>
    </main>
    """
  end
end
