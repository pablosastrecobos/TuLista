# 🛒 TuLista ([tulista.sastre.dev](https://tulista.sastre.dev))

Aplicación web colaborativa de listas de la compra en **tiempo real**, construida con **Elixir** y **Phoenix LiveView**. Pensada para organizar compras compartidas con familia o compañeros de piso de forma instantánea, sin registros ni contraseñas.

---

## ✨ Características principales

* **Sincronización en tiempo real (`Phoenix PubSub`):** Añade, tacha o elimina productos y observa los cambios reflejados al instante en todos los dispositivos conectados sin recargar la página.
* **Presencia en vivo (`Phoenix Presence`):** Visualiza qué miembros de la lista están conectados en ese momento y quién añadió cada producto mediante etiquetas de color.
* **Acceso Zero-Auth:** Sin formularios de registro ni contraseñas. Al entrar se genera automáticamente un perfil de invitado persistente mediante cookies firmadas de sesión, personalizable con alias y color en cualquier momento.
* **Listas compartibles por código:** Crea listas con icono personalizado y compártelas al instante mediante un código único (ej. `#X8K-92P`) o enlace directo.
* **Instalable como PWA:** Incluye `manifest.json`, iconos adaptativos y Service Worker (`sw.js`) para usarla como aplicación nativa en móviles iOS y Android.

---

## 🛠️ Stack tecnológico

* **Backend & Tiempo Real:** Elixir, Phoenix Framework, Phoenix LiveView, Phoenix PubSub, Phoenix Presence
* **Base de datos:** PostgreSQL + Ecto (claves primarias UUID `binary_id`)
* **Frontend:** HTML5 semántico, CSS3 moderno (Responsive & PWA-ready), JavaScript ligero con esbuild
* **Infraestructura:** Docker & Docker Compose

---

## 🛠️ Estructura del proyecto

```
├── assets/                 # Código fuente JS/CSS compilado por esbuild
├── config/                 # Configuración de Phoenix, Ecto y entornos
├── lib/
│   ├── tulista/
│   │   ├── compras/        # Esquemas Lista y Producto (UUID)
│   │   ├── cuentas/        # Esquema Usuario (perfil invitado)
│   │   ├── compras.ex      # Contexto de listas, productos y PubSub
│   │   └── cuentas.ex      # Contexto de gestión de sesión y perfil
│   └── tulista_web/
│       ├── components/     # Layouts raíz y componentes HEEx
│       ├── controllers/    # Controlador de la landing page
│       ├── live/           # HomeLive (dashboard) y ListaLive (tiempo real)
│       ├── plugs/          # CargarUsuario & UsuarioAuth (Zero-Auth)
│       └── presence.ex     # Rastreo de usuarios conectados en vivo
├── priv/
│   ├── repo/migrations/    # Migraciones de PostgreSQL
│   └── static/             # CSS unificado, imágenes, manifest.json y sw.js
└── docker-compose.yml      # Orquestación de servicios web y db
```

---

🌐 **Demo en vivo:** [https://tulista.sastre.dev](https://tulista.sastre.dev)

---

## Autoria

La arquitectura funcional, el diseño visual (UI/UX) y la maquetación fueron concebidos y desarrollados por SASTRE.DEV. Durante la implementación en Elixir y Phoenix LiveView se utilizó asistencia de IA como herramienta de apoyo para agilizar la escritura de código, consultas sobre Ecto/PubSub/Presence y depuración.

Disponible bajo licencia MIT.

 <!--## 🚀 Instalación y puesta en marcha en local

### Requisitos previos
* [Docker](https://www.docker.com/) y Docker Compose instalados.

### Pasos

1. **Clona el repositorio:**
   ```bash
   git clone [https://github.com/tu-usuario/tulista.git](https://github.com/tu-usuario/tulista.git)
   cd tulista -->
