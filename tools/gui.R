# Helpers for guis.md: draw the notes' Tk windows on a virtual screen during a
# build, press their buttons, and save pictures of them. Not part of the notes.

start_screen <- function() {
  root <- Sys.getenv("CONDA_PREFIX")
  dir <- tempfile("screen"); dir.create(dir, mode = "0700")
  # use only the fonts that come with the book's environment
  writeLines(sprintf('<?xml version="1.0"?>
<!DOCTYPE fontconfig SYSTEM "fonts.dtd">
<fontconfig><dir>%s/fonts</dir><cachedir>%s/fc</cachedir>
<alias><family>sans-serif</family><prefer><family>Ubuntu</family></prefer></alias>
<alias><family>Helvetica</family><prefer><family>Ubuntu</family></prefer></alias>
<alias><family>courier</family><prefer><family>DejaVu Sans Mono</family></prefer></alias>
</fontconfig>', root, dir), file.path(dir, "fonts.conf"))
  Sys.setenv(FONTCONFIG_FILE = file.path(dir, "fonts.conf"))
  # the screen closes when this R session ends
  writeLines(c(
    "export XDG_RUNTIME_DIR=$1; cd $1",
    "weston --backend=headless --renderer=pixman --socket=book --idle-time=0 --no-config --width=1200 --height=900 >weston.log 2>&1 & w=$!",
    "for i in $(seq 100); do [ -S book ] && break; sleep .1; done",
    "WAYLAND_DISPLAY=book Xwayland -displayfd 3 -geometry 1200x900 -dpi 96 -shm -nolisten tcp 3>display >xwayland.log 2>&1 & x=$!",
    "while kill -0 $2 2>/dev/null && kill -0 $x 2>/dev/null; do sleep 1; done",
    "kill $x $w 2>/dev/null"), file.path(dir, "screen.sh"))
  system2("bash", c(file.path(dir, "screen.sh"), dir, Sys.getpid()),
          wait = FALSE, stdout = FALSE, stderr = FALSE)
  f <- file.path(dir, "display")
  for (i in 1:150) { if (file.exists(f) && file.size(f) > 1) break; Sys.sleep(.1) }
  if (!file.exists(f) || file.size(f) < 2) stop("the virtual screen did not start; see ", dir)
  Sys.setenv(DISPLAY = paste0(":", readLines(f)[1]))
}

picture <- function(name) file.path(tempdir(), paste0(name, ".png"))

redraw <- function() for (i in 1:3) { tcltk::tcl("update"); Sys.sleep(.1) }

# save a picture of a window
snap <- function(win, name) {
  id <- if (is.character(win)) win else win$ID
  tcltk::tcl("raise", id); redraw()
  status <- system2("import", c("-window", tcltk::tclvalue(tcltk::tcl("winfo", "id", id)), picture(name)))
  if (status != 0) stop("could not save a picture of ", name)
  invisible()
}

# press the button with this label
press <- function(win, label) {
  walk <- function(id) {
    if (tcltk::tclvalue(tcltk::tcl("winfo", "class", id)) == "Button" &&
        tcltk::tclvalue(tcltk::tcl(id, "cget", "-text")) == label) return(id)
    for (k in as.character(tcltk::tcl("winfo", "children", id)))
      if (!is.null(found <- walk(k))) return(found)
  }
  b <- walk(if (is.character(win)) win else win$ID)
  if (is.null(b)) stop("no button ", label)
  tcltk::tcl(b, "invoke"); invisible()
}

# show saved pictures side by side
show_windows <- function(...) {
  files <- vapply(c(...), picture, "")
  out <- tempfile(fileext = ".png")
  system2("magick", c(rbind(files, ""), "-background", "white", "-gravity", "north",
                      "-bordercolor", "white", "-border", "15x4", "+append", out))
  IRdisplay::display_png(file = out)
}
