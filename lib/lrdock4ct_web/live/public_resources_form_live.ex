defmodule Lrdock4ctWeb.PublicResourcesFormLive do
  use Lrdock4ctWeb, :live_view
  alias Lrdock4ct.Ontology


  on_mount {Lrdock4ctWeb.LiveAuth, :require_auth}
  # CARREGAR TRIPLOS DA CAMADA 2 E 4
  def mount(_params, session, socket) do
    admin_name = Map.get(session, "admin_username")
    account_id = session["account_id"]
    recurso = %Ontology.Recurso{}
    changeset = Ontology.Recurso.changeset(recurso, %{})

    socket =
      socket
      |> assign(:admin_name, admin_name)
      |> assign(:linguagens, Ontology.list_linguagem())
      |> assign(:disciplinas, Ontology.list_disciplina())
      |> assign(:anos, Ontology.list_individuos())
      |> assign(:categorias, Ontology.list_categoria())
      |> assign(:conceitos, Ontology.list_concepts())
      |> assign(:subjects_ids, nil)
      |> assign(:removed_cover_image, false)
      |> assign(:languages_ids, nil)
      |> assign(:years_ids, nil)
      |> assign(:concepts_ids, nil)
      |> assign(:guidelines_ids, nil)
      |> assign(:subjects_names, nil)
      |> assign(:languages_names, nil)
      |> assign(:years_names, nil)
      |> assign(:concepts_names, nil)
      |> assign(:guidelines_names, nil)
      |> assign(:form_params, nil)
      |> assign(:initialized, false)
      |> assign(:show_flash_model, nil)
      |> assign(:recurso, recurso)
      |> assign(:mode, :new)
      |> assign(:removed_file_paths, [])
      |> assign(:page_title, "New Learning Resource")
      |> assign(:form, to_form(changeset))
      |> assign(:current_account_id, account_id)
      |> allow_upload(:files, accept: ~w(.pdf .doc .docx .png .jpg .zip), max_entries: 10)
      |> allow_upload(:cover_image, accept: ~w(.jpg .jpeg .png), max_entries: 1)

    {:ok, socket}
  end

  def handle_params(%{"id" => id}, _url, socket) do
    recurso = Ontology.get_recurso!(id)
    changeset = Ontology.Recurso.changeset(recurso, %{})

    socket =
      socket
      |> assign(:recurso, recurso)
      |> assign(:removed_file_paths, [])
      |> assign(:removed_cover_image, false)
      |> assign(:subjects_ids, Enum.map(recurso.subjects, & &1.id))
      |> assign(:languages_ids, Enum.map(recurso.languages, & &1.id))
      |> assign(:years_ids, Enum.map(recurso.individuos, & &1.id))
      |> assign(:concepts_ids, Enum.map(recurso.concepts, & &1.id))
      |> assign(:guidelines_ids, Enum.map(recurso.guidelines, & &1.id))
      |> assign(:subjects_names, Enum.map(recurso.subjects, & &1.nome))
      |> assign(:languages_names, Enum.map(recurso.languages, & &1.nome))
      |> assign(:years_names, Enum.map(recurso.individuos, & &1.nome))
      |> assign(:concepts_names, Enum.map(recurso.concepts, & &1.nome))
      |> assign(:guidelines_names, Enum.map(recurso.guidelines, & &1.nome))
      |> assign(:mode, :edit)
      |> assign(:page_title, "Edit Learning Resource")
      |> assign(:form, to_form(changeset))

    {:noreply, socket}
  end

  def handle_params(_, _url, socket) do
    {:noreply, socket}
  end

  def handle_event("validate", %{"recurso" => params}, socket) do

    changeset =
      socket.assigns.recurso
      |> Lrdock4ct.Ontology.change_recurso(params)
      |> Map.put(:action, :validate)

    {:noreply, assign(socket, form: to_form(changeset))}
  end

  def handle_event("noop", _params, socket) do
    {:noreply, socket}
  end

  def handle_event("save", %{"recurso" => params}, socket) do
    # Converte strings de inteiros
    params =
      params
      |> convert_to_integer("min_age")
      |> convert_to_integer("max_age")
      |> convert_to_integer("category_id")
      |> convert_id_lists(["concepts", "subjects", "languages", "years", "guidelines"])

    uploaded_files =
      consume_uploaded_entries(socket, :files, fn %{path: tmp_path}, entry ->
        {:ok, save_upload(tmp_path, entry.client_name)}
      end)

    cover_image =
      consume_uploaded_entries(socket, :cover_image, fn %{path: tmp_path}, entry ->
        {:ok, save_upload(tmp_path, entry.client_name)}
      end)
      |> List.first()

    params =
      params
      |> Map.put("file_paths", uploaded_files)
      |> Map.put("cover_image_path", cover_image)

    params = Map.put(params, "created_by_id", socket.assigns.current_account_id)

    case socket.assigns.mode do
      :new ->
        case Lrdock4ct.Ontology.create_recurso(params) do
          {:ok, _recurso} ->
            {:noreply,
            socket
            |> put_flash(:info, "Resource created successfully")
            |> assign(:show_flash_model, "ok" )}
            #|> push_navigate(to: "/resources")
          {:error, %Ecto.Changeset{} = changeset} ->

            {:noreply,
            socket
            |> put_flash(:info, "Error creating resource")
            |> assign(:form, to_form(changeset))
            |> assign(:show_flash_model, "er" )}
        end
      :edit ->
        recurso = socket.assigns.recurso
        removed = socket.assigns[:removed_file_paths] || []

        existing_files =
          (recurso.file_paths || [])
          |> Enum.reject(&(&1 in removed))

        all_files = existing_files ++ uploaded_files

        cover_image_path =
          cond do
            cover_image != nil -> cover_image
            socket.assigns[:removed_cover_image] -> nil
            true -> recurso.cover_image_path
          end

        params =
          params
          |> Map.put("file_paths", all_files)
          |> Map.put("cover_image_path", cover_image_path)

        case Ontology.update_recurso(recurso, params) do
          {:ok, _} ->
            {:noreply,
            socket
            |> put_flash(:info, "Resource updated successfully")
            |> assign(:show_flash_model, "ok" )}

          {:error, changeset} ->
            {:noreply,
            socket
            |> put_flash(:info, "Error updating resource")
            |> assign(:form, to_form(changeset))
            |> assign(:show_flash_model, "er" )}
        end
    end
  end

  def handle_event("confirm_flash_model", _, socket) do
    {:noreply,
    socket
    |> assign(:show_flash_model, nil)
    |> push_navigate(to: "/resources")}
  end

  def handle_event("close_flash_model", _, socket) do
    {:noreply, assign(socket, show_flash_model: nil)}
  end

  def handle_event("cancel_upload", %{"ref" => ref}, socket) do
    {:noreply, cancel_upload(socket, :files, ref)}
  end

  def handle_event("remove_existing_file", %{"path" => path}, socket) do
    {:noreply, assign(socket, :removed_file_paths, [path | (socket.assigns[:removed_file_paths] || [])])}
  end

  def handle_event("cancel_upload_cover", %{"ref" => ref}, socket) do
    {:noreply, cancel_upload(socket, :cover_image, ref)}
  end

  def handle_event("remove_cover_image", _, socket) do
    {:noreply, assign(socket, :removed_cover_image, true)}
  end

  defp save_upload(tmp_path, client_name) do
    uploads_dir = Path.join(:code.priv_dir(:lrdock4ct), "static/uploads")
    File.mkdir_p!(uploads_dir)

    ext = Path.extname(client_name)
    safe_name = "#{Ecto.UUID.generate()}#{ext}"

    dest = Path.join(uploads_dir, safe_name)
    File.cp!(tmp_path, dest)

    "/uploads/#{safe_name}"
  end

  # Função auxiliar para converter strings para inteiros
  defp convert_to_integer(params, key) do
    case Map.get(params, key) do
      nil -> params
      "" -> Map.put(params, key, nil)
      value -> Map.put(params, key, String.to_integer(value))
    end
  end

  # Função auxiliar para converter listas de strings para listas de inteiros
  defp convert_id_lists(params, keys) do
    Enum.reduce(keys, params, fn key, acc ->
      case Map.get(acc, key) do
        nil -> Map.put(acc, key, [])  # Se não houver seleção, retorna lista vazia
        list when is_list(list) -> Map.put(acc, key, Enum.map(list, &String.to_integer/1))
        value -> Map.put(acc, key, [String.to_integer(value)])
      end
    end)
  end



  def render(assigns) do
    ~H"""
    <style>
      [x-cloak] { display: none !important; }
    </style>



    <div class="min-h-screen bg-[#f4f5fb]">
      <main class="p-8">
        <div style="background-color:rgb(255, 255, 255);" class="space-y-6 text-black justify-center px-6 py-10 items-center rounded-t-md shadow">
          <div>
            <h1 class="text-3xl font-bold text-center">
              <%= if @mode == :edit do %>
                Editing Learning Resource
              <% else %>
                New Learning Resource
              <% end %>
            </h1>
          </div>
          <div>
            <p class="text-center mt-2">Please provide us with all the information needed about the resource you want to add</p>
          </div>
        </div>
        <.form for={@form} phx-change="validate" phx-submit="save" enctype="multipart/form-data" class="bg-[#f4f5fb]">
          <div id="uploads-wrapper">
            <div class="bg-white rounded-xl shadow p-6 mb-8">

              <!-- Upload cover -->
              <div class="flex justify-center items-center gap-4" >
                <label for="cover-input" class="text-lg font-medium text-black">
                  Upload Cover Image
                </label>
                <.live_file_input upload={@uploads.cover_image} phx-hook="PreserveUpload" id="cover-input"/>
              </div>

              <div>
                <%= if @uploads.cover_image.entries != [] do %>
                  <%= for entry <- @uploads.cover_image.entries do %>
                    <div class="relative w-full max-w-4xl mx-auto">
                      <.live_img_preview entry={entry} class="w-full h-[400px] object-cover rounded-lg"/>
                      <button type="button" phx-click="cancel_upload_cover" phx-value-ref={entry.ref}
                        class="absolute top-2 right-2 bg-red-500 hover:bg-red-700 text-white rounded-full w-7 h-7 flex items-center justify-center font-bold">
                        ✕
                      </button>
                    </div>
                  <% end %>
                <% else %>
                  <%= if @recurso.cover_image_path && !@removed_cover_image do %>
                    <div class="relative w-full max-w-4xl mx-auto">
                      <img src={@recurso.cover_image_path} class="w-full h-[400px] object-cover rounded-lg"/>
                      <button type="button" phx-click="remove_cover_image"
                        class="absolute top-2 right-2 bg-red-500 hover:bg-red-700 text-white rounded-full w-7 h-7 flex items-center justify-center font-bold">
                        ✕
                      </button>
                    </div>
                  <% else %>
                    <div class="w-full max-w-4xl mx-auto h-[400px] bg-gray-200 rounded-lg flex items-center justify-center">
                      <Heroicons.photo solid class="w-24 h-24 text-gray-400"/>
                    </div>
                  <% end %>
                <% end %>
              </div>
              <div>
                <label for="files-input" class="block text-lg font-medium text-black mb-1">
                  Upload Files
                </label>
                <.live_file_input upload={@uploads.files} phx-hook="PreserveUpload" id="files-input"/>
              </div>

              <%= for entry <- @uploads.files.entries do %>
                <div class="flex items-center gap-2 text-sm text-gray-600 mt-1">
                  <span>Selected: <%= entry.client_name %></span>
                  <button
                    type="button"
                    phx-click="cancel_upload"
                    phx-value-ref={entry.ref}
                    class="text-red-500 hover:text-red-700 font-bold leading-none"
                  >
                    ✕
                  </button>
                </div>
              <% end %>

              <!-- ficheiros já existentes (edit) -->
              <%= if @recurso && @recurso.file_paths do %>
                <p class="text-sm mt-2 font-semibold">Existing files:</p>
                <ul class="list-disc ml-5 text-sm">
                  <%= for path <- ((@recurso.file_paths || []) -- (@removed_file_paths || [])) do %>
                    <li class="flex items-center gap-2">
                      <span><%= Path.basename(path) %></span>
                      <button type="button" phx-click="remove_existing_file" phx-value-path={path}
                        class="text-red-500 hover:text-red-700 font-bold">✕</button>
                    </li>
                  <% end %>
                </ul>
              <% end %>
            </div>
          </div>

        <!-- Form ADICIONAR MARGEM -->
          <table class="table-auto w-full border border-gray-300 text-base">
            <tbody>
              <tr>
                <td class="p-2 font-semibold">Title</td>
                <td class="p-2">
                  <input type="text" name="recurso[title]" value={@form[:title].value || ""} class="w-full border rounded px-2 py-1" />
                </td>
              </tr>


              <tr>
                <td class="p-2 font-semibold">Learning Objective</td>
                <td class="p-2">
                  <textarea type="text" name="recurso[objective]" class="w-full border rounded px-2 py-1"><%= @form[:objective].value || "" %></textarea>
                </td>
              </tr>

              <tr>
                <td class="p-2 font-semibold">Description</td>
                <td class="p-2">
                  <textarea type="text" name="recurso[description]" class="w-full border rounded px-2 py-1" ><%= @form[:description].value || "" %></textarea>
                </td>
              </tr>

              <tr>
                <td class="p-2 font-semibold">Category</td>
                <td class="p-2">
                  <div
                    x-data={"{
                      open: false,
                      search: '',
                      selectedId: #{@recurso && @recurso.category_id || "null"},
                      selectedName: #{Jason.encode!(
                        (@recurso &&
                          Enum.find(@categorias, &(&1.id == @recurso.category_id)) &&
                          Enum.find(@categorias, &(&1.id == @recurso.category_id)).nome) || ""
                      )},

                      select(id, name) {
                        this.selectedId = id
                        this.selectedName = name
                        this.open = false
                      },

                      label() {
                        return this.selectedName || 'Select Category'
                      }
                    }"}
                    class="relative w-72"
                  >
                    <input
                      type="text"
                      readonly
                      @click="open = true"
                      x-bind:value="label()"
                      class="w-full cursor-pointer rounded-md border border-gray-300 bg-white px-3 py-2 text-sm"
                    />

                    <input
                      type="hidden"
                      name="recurso[category_id]"
                      x-model="selectedId"
                    />

                    <!-- BACKDROP -->
                    <div
                      x-show="open"
                      x-cloak
                      @click="open = false"
                      class="fixed inset-0 z-0"
                    ></div>

                    <!-- DROPDOWN -->
                    <div
                      x-show="open"
                      x-cloak
                      class="absolute z-10 mt-1 w-full max-h-64 rounded-md border bg-white shadow"
                    >

                      <!-- SEARCH -->
                      <input
                        type="text"
                        placeholder="Search Category..."
                        x-model="search"
                        class="m-2 w-[calc(100%-1rem)] rounded-md border px-2 py-1 text-sm"
                      />

                      <!-- LIST -->
                      <div class="max-h-48 overflow-auto p-2 space-y-1 text-sm">

                        <%= for categoria <- @categorias do %>
                          <div
                            x-show={"'#{categoria.nome}'.toLowerCase().includes(search.toLowerCase())"}
                            class="flex items-center gap-2 rounded px-2 py-1 hover:bg-gray-100 cursor-pointer"
                            @click={"select(#{categoria.id}, '#{categoria.nome}')"}
                          >
                            <%= categoria.nome %>
                          </div>
                        <% end %>

                      </div>
                    </div>

                  </div>
                </td>
              </tr>

              <tr>
                <td class="p-2 font-semibold">Type</td>
                <td class="p-2">
                  <div
                    x-data={"{
                      open: false,
                      selected: #{Jason.encode!(@recurso && @recurso.type || "")},
                      select(value) {
                        this.selected = value
                        this.open = false
                      }
                    }"}
                    class="relative inline-block text-left"
                  >

                    <!-- BOTÃO -->
                    <button
                      @click="open = !open"
                      type="button"
                      class="inline-flex justify-between w-48 rounded-md border border-gray-300 shadow-sm px-4 py-2 bg-white text-sm font-medium text-gray-700 hover:bg-gray-50"
                    >
                      <span x-text="selected || 'Select Type'"></span>

                      <svg class="-mr-1 ml-2 h-5 w-5" fill="currentColor" viewBox="0 0 20 20">
                        <path
                          fill-rule="evenodd"
                          d="M5.23 7.21a.75.75 0 011.06.02L10 11.293l3.71-4.063a.75.75 0 011.08 1.04l-4.25 4.667a.75.75 0 01-1.08 0L5.21 8.27a.75.75 0 01.02-1.06z"
                          clip-rule="evenodd"
                        />
                      </svg>
                    </button>

                    <input
                      type="hidden"
                      name="recurso[type]"
                      x-model="selected"
                    />

                    <!-- DROPDOWN -->
                    <div
                      x-show="open"
                      x-cloak
                      @click.outside="open = false"
                      class="mt-2 w-48 bg-white border rounded border-black shadow z-10 absolute"
                    >

                      <div class="p-2 space-y-1 text-sm">

                        <div
                          @click="select('Plugged')"
                          class="cursor-pointer rounded px-2 py-1 hover:bg-gray-100"
                        >
                          Plugged
                        </div>

                        <div
                          @click="select('Unplugged')"
                          class="cursor-pointer rounded px-2 py-1 hover:bg-gray-100"
                        >
                          Unplugged
                        </div>

                        <div
                          @click="select('Both')"
                          class="cursor-pointer rounded px-2 py-1 hover:bg-gray-100"
                        >
                          Both
                        </div>
                      </div>
                    </div>
                  </div>
                </td>
              </tr>

              <tr>
                <td class="p-2 font-semibold">Materials</td>
                <td class="p-2">
                  <textarea type="text" name="recurso[materials]" class="w-full border rounded px-2 py-1"><%=@form[:materials].value || ""%></textarea>
                </td>
              </tr>

              <tr>
                <td class="p-2 font-semibold">Subjects</td>
                <td class="p-2">
                  <div
                    x-data={"{
                      open: false,
                      search: '',

                      selectedIds: #{Jason.encode!(@subjects_ids || [])},
                      selectedNames: #{Jason.encode!(@subjects_names || [])},

                      toggle(id, name) {

                        if (this.selectedIds.includes(id)) {

                          this.selectedIds =
                            this.selectedIds.filter(v => v !== id)

                          this.selectedNames =
                            this.selectedNames.filter(v => v !== name)

                        } else {

                          this.selectedIds.push(id)
                          this.selectedNames.push(name)
                        }
                      },

                      isSelected(id) {
                        return this.selectedIds.includes(id)
                      },

                      label() {
                        return this.selectedNames.length
                          ? this.selectedNames.join(', ')
                          : 'Select subjects'
                      }
                    }"}
                    class="relative w-72"
                  >

                    <!-- INPUT VISUAL -->
                    <input
                      type="text"
                      readonly
                      @click="open = true"
                      x-bind:value="label()"
                      class="w-full cursor-pointer rounded-md border border-gray-300 bg-white px-3 py-2 text-sm"
                    />

                    <!-- INPUTS REAIS -->
                    <template x-for="id in selectedIds" x-bind:key="id">
                      <input
                        type="hidden"
                        name="recurso[subjects][]"
                        x-bind:value="id"
                      />
                    </template>

                    <!-- OVERLAY -->
                    <div
                      x-show="open"
                      x-cloak
                      @click="open = false"
                      class="fixed inset-0 z-0"
                    ></div>

                    <!-- DROPDOWN -->
                    <div
                      x-show="open"
                      x-cloak
                      class="absolute z-10 mt-1 w-full max-h-64 rounded-md border bg-white shadow"
                    >

                      <!-- SEARCH -->
                      <input
                        type="text"
                        placeholder="Search subjects..."
                        x-model="search"
                        class="m-2 w-[calc(100%-1rem)] rounded-md border px-2 py-1 text-sm"
                      />

                      <!-- LISTA -->
                      <div class="max-h-48 overflow-auto p-2 space-y-1 text-sm">

                        <%= for disciplina <- @disciplinas do %>

                          <div
                            x-show={"'#{disciplina.nome}'.toLowerCase().includes(search.toLowerCase())"}
                            @click={"toggle(#{disciplina.id}, '#{disciplina.nome}')"}
                            class="flex items-center gap-2 rounded px-2 py-1 hover:bg-gray-100 cursor-pointer"
                          >

                            <!-- CHECK VISUAL -->
                            <div
                              class="w-4 h-4 border rounded flex items-center justify-center"
                              x-bind:class="isSelected($el.dataset.id) ? 'bg-blue-500 text-white border-blue-500' : 'bg-white border-gray-300'"
                              data-id={"#{disciplina.id}"}
                            >
                              <span x-show={"isSelected(#{disciplina.id})"}>✓</span>
                            </div>
                            <span><%= disciplina.nome %></span>
                          </div>

                        <% end %>

                      </div>
                    </div>

                  </div>

                </td>
              </tr>
              <tr>
                <td class="p-2 font-semibold">Languages</td>
                <td class="p-2">
                  <div
                    x-data={"{
                      open: false,
                      search: '',

                      selectedIds: #{Jason.encode!(@languages_ids || [])},
                      selectedNames: #{Jason.encode!(@languages_names || [])},

                      toggle(id, name) {

                        if (this.selectedIds.includes(id)) {

                          this.selectedIds =
                            this.selectedIds.filter(v => v !== id)

                          this.selectedNames =
                            this.selectedNames.filter(v => v !== name)

                        } else {

                          this.selectedIds.push(id)
                          this.selectedNames.push(name)
                        }
                      },

                      isSelected(id) {
                        return this.selectedIds.includes(id)
                      },

                      label() {
                        return this.selectedNames.length
                          ? this.selectedNames.join(', ')
                          : 'Select Languages'
                      }
                    }"}
                    class="relative w-72"
                  >

                    <!-- INPUT VISUAL -->
                    <input
                      type="text"
                      readonly
                      @click="open = true"
                      x-bind:value="label()"
                      class="w-full cursor-pointer rounded-md border border-gray-300 bg-white px-3 py-2 text-sm"
                    />

                    <template x-for="id in selectedIds" x-bind:key="id">
                      <input
                        type="hidden"
                        name="recurso[languages][]"
                        x-bind:value="id"
                      />
                    </template>

                    <div
                      x-show="open"
                      x-cloak
                      @click="open = false"
                      class="fixed inset-0 z-0"
                    ></div>

                    <!-- DROPDOWN -->
                    <div
                      x-show="open"
                      x-cloak
                      class="absolute z-10 mt-1 w-full max-h-64 rounded-md border bg-white shadow"
                    >

                      <!-- SEARCH -->
                      <input
                        type="text"
                        placeholder="Search Languages..."
                        x-model="search"
                        class="m-2 w-[calc(100%-1rem)] rounded-md border px-2 py-1 text-sm"
                      />

                      <!-- LISTA -->
                      <div class="max-h-48 overflow-auto p-2 space-y-1 text-sm">

                        <%= for linguagem <- @linguagens do %>

                          <div
                            x-show={"'#{linguagem.nome}'.toLowerCase().includes(search.toLowerCase())"}
                            @click={"toggle(#{linguagem.id}, '#{linguagem.nome}')"}
                            class="flex items-center gap-2 rounded px-2 py-1 hover:bg-gray-100 cursor-pointer"
                          >

                            <div
                              class="w-4 h-4 border rounded flex items-center justify-center"
                              x-bind:class="isSelected($el.dataset.id) ? 'bg-blue-500 text-white border-blue-500' : 'bg-white border-gray-300'"
                              data-id={"#{linguagem.id}"}
                            >
                              <span x-show={"isSelected(#{linguagem.id})"}>✓</span>
                            </div>
                            <span><%= linguagem.nome %></span>
                          </div>
                        <% end %>
                      </div>
                    </div>
                  </div>
                </td>
              </tr>

              <tr>
                <td class="p-2 font-semibold">Scholar Years</td>
                <td class="p-2">
                  <div
                    x-data={"{
                      open: false,
                      search: '',

                      selectedIds: #{Jason.encode!(@years_ids || [])},
                      selectedNames: #{Jason.encode!(@years_names || [])},

                      toggle(id, name) {

                        if (this.selectedIds.includes(id)) {

                          this.selectedIds =
                            this.selectedIds.filter(v => v !== id)

                          this.selectedNames =
                            this.selectedNames.filter(v => v !== name)

                        } else {

                          this.selectedIds.push(id)
                          this.selectedNames.push(name)
                        }
                      },

                      isSelected(id) {
                        return this.selectedIds.includes(id)
                      },

                      label() {
                        return this.selectedNames.length
                          ? this.selectedNames.join(', ')
                          : 'Select Scholar Years'
                      }
                    }"}
                    class="relative w-72"
                  >

                    <!-- INPUT VISUAL -->
                    <input
                      type="text"
                      readonly
                      @click="open = true"
                      x-bind:value="label()"
                      class="w-full cursor-pointer rounded-md border border-gray-300 bg-white px-3 py-2 text-sm"
                    />

                    <!-- INPUTS REAIS -->
                    <template x-for="id in selectedIds" x-bind:key="id">
                      <input
                        type="hidden"
                        name="recurso[years][]"
                        x-bind:value="id"
                      />
                    </template>

                    <!-- OVERLAY -->
                    <div
                      x-show="open"
                      x-cloak
                      @click="open = false"
                      class="fixed inset-0 z-0"
                    ></div>

                    <!-- DROPDOWN -->
                    <div
                      x-show="open"
                      x-cloak
                      class="absolute z-10 mt-1 w-full max-h-64 rounded-md border bg-white shadow"
                    >

                      <!-- SEARCH -->
                      <input
                        type="text"
                        placeholder="Search scholar years..."
                        x-model="search"
                        class="m-2 w-[calc(100%-1rem)] rounded-md border px-2 py-1 text-sm"
                      />

                      <!-- LISTA -->
                      <div class="max-h-48 overflow-auto p-2 space-y-1 text-sm">

                        <%= for ano <- @anos do %>
                          <%= if ano.camada == 2 do %>
                            <div
                              x-show={"'#{ano.nome}'.toLowerCase().includes(search.toLowerCase())"}
                              @click={"toggle(#{ano.id}, '#{ano.nome}')"}
                              class="flex items-center gap-2 rounded px-2 py-1 hover:bg-gray-100 cursor-pointer"
                            >
                              <!-- CHECK VISUAL -->
                              <div
                                class="w-4 h-4 border rounded flex items-center justify-center"
                                x-bind:class="isSelected($el.dataset.id) ? 'bg-blue-500 text-white border-blue-500' : 'bg-white border-gray-300'"
                                data-id={"#{ano.id}"}
                              >
                                <span x-show={"isSelected(#{ano.id})"}>✓</span>
                              </div>
                              <span><%= ano.nome %></span>
                            </div>
                          <% end %>
                        <% end %>
                      </div>
                    </div>
                  </div>
                </td>
              </tr>

              <tr>
                <td class="p-2 font-semibold">Requirements</td>
                <td class="p-2">
                  <textarea type="text" name="recurso[requirements]" class="w-full border rounded px-2 py-1"><%=@form[:requirements].value || ""%></textarea>
                </td>
              </tr>

              <tr>
                <td class="p-2 font-semibold">Usage Rules</td>
                <td class="p-2">
                  <textarea type="text" name="recurso[usage_rules]" class="w-full border rounded px-2 py-4"><%=@form[:usage_rules].value || ""%></textarea>
                </td>
              </tr>

              <tr>
                <td class="p-2 font-semibold">Evaluation Method</td>
                <td class="p-2">
                  <textarea type="text" name="recurso[evaluation_method]" class="w-full border rounded px-2 py-4"><%=@form[:evaluation_method].value || ""%></textarea>
                </td>
              </tr>
              <tr>
                <td class="p-2 font-semibold">Age</td>

                <td class="p-2">
                  <div class="flex gap-6">

                    <!-- MIN AGE -->
                    <div class="flex items-center gap-2">
                      <label for="min_age" class="text-sm font-medium">
                        Minimum
                      </label>

                      <select
                        name="recurso[min_age]"
                        id="min_age"
                        class="rounded-md border border-gray-300 px-2 pr-8 h-10 w-24 text-sm bg-white"
                      >
                        <%= for age <- 3..30 do %>
                          <option
                            value={age}
                            selected={to_string(age) == to_string(@form[:min_age].value || 3)}
                          >
                            <%= age %>
                          </option>
                        <% end %>
                      </select>
                    </div>

                    <!-- MAX AGE -->
                    <div class="flex items-center gap-2">
                      <label for="max_age" class="text-sm font-medium">
                        Maximum
                      </label>

                      <select
                        name="recurso[max_age]"
                        id="max_age"
                        class="rounded-md border border-gray-300 px-2 pr-8 h-10 w-24 text-sm bg-white"
                      >
                        <option value="">None</option>

                        <%= for age <- 3..30 do %>
                          <option
                            value={age}
                            selected={to_string(age) == to_string(@form[:max_age].value)}
                          >
                            <%= age %>
                          </option>
                        <% end %>
                      </select>
                    </div>

                  </div>
                </td>
              </tr>

              <tr>
                <td class="p-2 font-semibold">Trains</td>
                <td class="p-2">
                  <div
                    x-data={"{
                      open: false,
                      search: '',

                      selectedIds: #{Jason.encode!(@concepts_ids || [])},
                      selectedNames: #{Jason.encode!(@concepts_names || [])},

                      toggle(id, name) {

                        if (this.selectedIds.includes(id)) {

                          this.selectedIds =
                            this.selectedIds.filter(v => v !== id)

                          this.selectedNames =
                            this.selectedNames.filter(v => v !== name)

                        } else {

                          this.selectedIds.push(id)
                          this.selectedNames.push(name)
                        }
                      },

                      isSelected(id) {
                        return this.selectedIds.includes(id)
                      },

                      label() {
                        return this.selectedNames.length
                          ? this.selectedNames.join(', ')
                          : 'Select Concepts'
                      }
                    }"}
                    class="relative w-72"
                  >

                    <!-- INPUT VISUAL -->
                    <input
                      type="text"
                      readonly
                      @click="open = true"
                      x-bind:value="label()"
                      class="w-full cursor-pointer rounded-md border border-gray-300 bg-white px-3 py-2 text-sm"
                    />

                    <!-- INPUTS REAIS -->
                    <template x-for="id in selectedIds" x-bind:key="id">
                      <input
                        type="hidden"
                        name="recurso[concepts][]"
                        x-bind:value="id"
                      />
                    </template>

                    <!-- OVERLAY -->
                    <div
                      x-show="open"
                      x-cloak
                      @click="open = false"
                      class="fixed inset-0 z-0"
                    ></div>

                    <!-- DROPDOWN -->
                    <div
                      x-show="open"
                      x-cloak
                      class="absolute z-10 mt-1 w-full max-h-64 rounded-md border bg-white shadow"
                    >

                      <!-- SEARCH -->
                      <input
                        type="text"
                        placeholder="Search concepts..."
                        x-model="search"
                        class="m-2 w-[calc(100%-1rem)] rounded-md border px-2 py-1 text-sm"
                      />

                      <!-- LISTA -->
                      <div class="max-h-48 overflow-auto p-2 space-y-1 text-sm">

                        <%= for conceito <- @conceitos do %>
                          <div
                            x-show={"'#{conceito.nome}'.toLowerCase().includes(search.toLowerCase())"}
                            @click={"toggle(#{conceito.id}, '#{conceito.nome}')"}
                            class="flex items-center gap-2 rounded px-2 py-1 hover:bg-gray-100 cursor-pointer"
                          >
                            <!-- CHECK VISUAL -->
                            <div
                              class="w-4 h-4 border rounded flex items-center justify-center"
                              x-bind:class="isSelected($el.dataset.id) ? 'bg-blue-500 text-white border-blue-500' : 'bg-white border-gray-300'"
                              data-id={"#{conceito.id}"}
                            >
                              <span x-show={"isSelected(#{conceito.id})"}>✓</span>
                            </div>
                            <span><%= conceito.nome %></span>
                          </div>
                        <% end %>
                      </div>
                    </div>
                  </div>
                </td>
              </tr>

              <tr>
                <td class="p-2 font-semibold">Duration</td>
                <td class="p-2">
                  <textarea type="text" name="recurso[duration]" class="w-full border rounded px-2 py-1" ><%=@form[:duration].value || ""%></textarea>
                </td>
              </tr>

              <tr>
                <td class="p-2 font-semibold">Neuroeducation Guidelines</td>
                <td class="p-2">
                  <div
                    x-data={"{
                      open: false,
                      search: '',

                      selectedIds: #{Jason.encode!(@guidelines_ids || [])},
                      selectedNames: #{Jason.encode!(@guidelines_names || [])},

                      toggle(id, name) {

                        if (this.selectedIds.includes(id)) {

                          this.selectedIds =
                            this.selectedIds.filter(v => v !== id)

                          this.selectedNames =
                            this.selectedNames.filter(v => v !== name)

                        } else {

                          this.selectedIds.push(id)
                          this.selectedNames.push(name)
                        }
                      },

                      isSelected(id) {
                        return this.selectedIds.includes(id)
                      },

                      label() {
                        return this.selectedNames.length
                          ? this.selectedNames.join(', ')
                          : 'Select Guidelines'
                      }
                    }"}
                    class="relative w-72"
                  >

                    <!-- INPUT VISUAL -->
                    <input
                      type="text"
                      readonly
                      @click="open = true"
                      x-bind:value="label()"
                      class="w-full cursor-pointer rounded-md border border-gray-300 bg-white px-3 py-2 text-sm"
                    />

                    <!-- INPUTS REAIS -->
                    <template x-for="id in selectedIds" x-bind:key="id">
                      <input
                        type="hidden"
                        name="recurso[guidelines][]"
                        x-bind:value="id"
                      />
                    </template>

                    <!-- OVERLAY -->
                    <div
                      x-show="open"
                      x-cloak
                      @click="open = false"
                      class="fixed inset-0 z-0"
                    ></div>

                    <!-- DROPDOWN -->
                    <div
                      x-show="open"
                      x-cloak
                      class="absolute z-10 mt-1 w-full max-h-64 rounded-md border bg-white shadow"
                    >

                      <!-- SEARCH -->
                      <input
                        type="text"
                        placeholder="Search Guidelines..."
                        x-model="search"
                        class="m-2 w-[calc(100%-1rem)] rounded-md border px-2 py-1 text-sm"
                      />

                      <!-- LISTA -->
                      <div class="max-h-48 overflow-auto p-2 space-y-1 text-sm">

                        <%= for conceito <- @conceitos do %>
                          <%= if conceito.camada == 4 do %>
                            <div
                              x-show={"'#{conceito.nome}'.toLowerCase().includes(search.toLowerCase())"}
                              @click={"toggle(#{conceito.id}, '#{conceito.nome}')"}
                              class="flex items-center gap-2 rounded px-2 py-1 hover:bg-gray-100 cursor-pointer"
                            >
                              <!-- CHECK VISUAL -->
                              <div
                                class="w-4 h-4 border rounded flex items-center justify-center"
                                x-bind:class="isSelected($el.dataset.id) ? 'bg-blue-500 text-white border-blue-500' : 'bg-white border-gray-300'"
                                data-id={"#{conceito.id}"}
                              >
                                <span x-show={"isSelected(#{conceito.id})"}>✓</span>
                              </div>
                              <span><%= conceito.nome %></span>
                            </div>
                          <% end %>
                        <% end %>
                      </div>
                    </div>
                  </div>
                </td>
              </tr>

              <tr>
                <td class="p-2 font-semibold">Author</td>
                <td class="p-2">
                  <textarea type="text" name="recurso[author]" class="w-full border rounded px-2 py-1"><%=@form[:author].value || ""%></textarea>
                </td>
              </tr>

              <tr>
                <td class="p-2 font-semibold">Link</td>
                <td class="p-2">
                  <textarea type="text" name="recurso[link]" class="w-full border rounded px-2 py-1"><%=@form[:link].value || ""%></textarea>
                </td>
              </tr>
            </tbody>
          </table>
          <div class="flex justify-center items-center gap-4">
            <button
              type="submit"
              class="px-4 py-3 rounded-lg bg-green-600 text-white hover:bg-green-700"
            >
              <%= if @mode == :edit do %>
                Update Resource
              <% else %>
                Add Resource
              <% end %>
            </button>
            <.link href={~p"/resources"}
              class="px-4 py-3 rounded-lg bg-red-600 text-white hover:bg-red-700"
            >
              Cancel
            </.link>
          </div>
        </.form>
      </main>
    </div>
    <%= if @show_flash_model do %>
      <!-- Background -->
      <div class="fixed inset-0 z-40 bg-black/50 pointer-events-none"></div>

      <!-- Modal -->
      <div class="fixed inset-0 z-50 flex items-center justify-center pointer-events-auto">
        <div class="relative bg-white w-full max-w-3xl rounded-2xl shadow-2xl p-6">

          <!-- Close -->
          <button
            phx-click={if @show_flash_model == "er", do: "close_flash_model", else: "confirm_flash_model"}
            class="absolute top-4 right-4 text-gray-400 hover:text-gray-600"
          >
            ✕
          </button>

          <!-- Header -->
          <div class="flex items-start gap-4">
            <!-- Icon -->
            <div class={if @show_flash_model == "er", do: "flex items-center justify-center w-12 h-12 rounded-full bg-red-100",  else: "flex items-center justify-center w-12 h-12 rounded-full bg-green-100"}>
              <Heroicons.information_circle class={if @show_flash_model == "er", do: "w-6 h-6 text-red-600",  else: "w-6 h-6 text-green-600"}/>
            </div>
            <div>
              <h3 class="text-lg font-semibold text-gray-900">
                <%= if @show_flash_model == "er", do: "Error!", else: "Success!" %>
              </h3>
              <div class="text-lg text-black">
                <%= for {type, msg} <- @flash do %>
                  <div class={"flash flash-#{type}"}>
                    <%= msg %>
                  </div>
                <% end %>
              </div>
            </div>
          </div>
            <!-- BUTTONS -->
          <div class="col-span-4 flex justify-end gap-3 mt-4">
            <button
              phx-click={if @show_flash_model == "er", do: "close_flash_model", else: "confirm_flash_model"}
              class="px-4 py-2 rounded bg-green-700 text-white"
            >
              OK
            </button>
          </div>
        </div>
      </div>
    <% end %>
    """
  end
end
