# yard-markdown-extended

Fork de [yard-markdown](https://github.com/skatkov/yard-markdown) de [Stanislav Katkov](https://github.com/skatkov), con tres features adicionales: filtrado por tag `@transcribe`, modo de salida en un solo archivo, y ruta relativa del archivo fuente en la documentación generada.

## Motivación

`yard-markdown` genera documentación Markdown excelente para gemas Ruby. Este fork agrega capacidades pensadas para flujos de trabajo donde se quiere documentar solo una parte de las clases (con `@transcribe`), o consolidar toda la documentación en un solo archivo para procesamiento posterior.

## Instalación

En tu `Gemfile`:

```ruby
gem 'yard-markdown-extended'
```

O instalarlo directamente:

```bash
gem install yard-markdown-extended
```

## Uso básico

```bash
yardoc --format markdown --load lib/yard-markdown.rb lib/**/*.rb
```

Esto genera un archivo `.md` por clase/módulo más un `index.csv` en el directorio de salida.

---

## Feature 1: Tag `@transcribe` y filtrado `--only-tagged`

Marcá las clases y métodos que querés documentar con el tag `@transcribe`:

```ruby
# @transcribe
# Esta clase se incluirá en la documentación filtrada.
class MiClase
  # @transcribe
  # Este método también se incluirá.
  def metodo_importante; end

  # Este método NO se incluirá con --only-tagged.
  def metodo_interno; end
end

# Esta clase NO aparecerá con --only-tagged.
class ClaseInterna
  def algo; end
end
```

Generá la documentación solo de los objetos con `@transcribe`:

```bash
yardoc --format markdown --load lib/yard-markdown.rb --only-tagged lib/**/*.rb
```

Si ningún objeto tiene el tag, se documenta todo (fallback seguro).

---

## Feature 2: Modo single-file (`--single-file` / `-S`)

Consolidá toda la documentación en un único archivo Markdown:

```bash
yardoc --format markdown --load lib/yard-markdown.rb --single-file lib/**/*.rb
```

Genera `documentation.md` con todas las clases separadas por `---`.

Para especificar el nombre del archivo de salida:

```bash
yardoc --format markdown --load lib/yard-markdown.rb --single-file --output-file api.md lib/**/*.rb
```

El `index.csv` se genera igual, con las rutas apuntando a `documentation.md#anchor`.

---

## Feature 3: Ruta del archivo fuente

Cada clase/módulo documentado incluye automáticamente la ruta relativa del archivo donde está definido:

```markdown
# Class MiClase

**Archivo:** `lib/mi_clase.rb`

Descripción de la clase...
```

Si la clase está definida en más de un archivo:

```markdown
**Archivo:** `lib/mi_clase.rb` (+2 mas)
```

No requiere ninguna configuración adicional.

---

## Referencia de flags CLI

| Flag | Descripción |
|------|-------------|
| `--only-tagged` | Solo documentar objetos con el tag `@transcribe` |
| `--single-file` / `-S` | Generar un único archivo Markdown con toda la documentación |
| `--output-file <nombre>` | Nombre del archivo cuando se usa `--single-file` (default: `documentation.md`) |

---

## Desarrollo

Clonar el repo y correr los tests:

```bash
git clone https://github.com/tu-usuario/yard-markdown-extended
cd yard-markdown-extended
bundle install
bundle exec rake test
```

Para generar documentación de ejemplo:

```bash
# Comportamiento original
yardoc --format markdown --load lib/yard-markdown.rb example_yard.rb

# Solo tagged
yardoc --format markdown --load lib/yard-markdown.rb --only-tagged test/example/example_transcribe.rb

# Modo single-file
yardoc --format markdown --load lib/yard-markdown.rb --single-file example_yard.rb
```

---

## Licencia

MIT — basado en [yard-markdown](https://github.com/skatkov/yard-markdown) © 2023 Stanislav Katkov. Ver [LICENSE.txt](LICENSE.txt).
