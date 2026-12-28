# Persist deprecation state in a namespace-owned environment for the session.
.msg_once_list <- new.env(parent = emptyenv())

show_message_once <- function(list_item, msg) {
  if (isTRUE(.msg_once_list[[list_item]])) {
    return(invisible(NULL))
  }
  age_inform(msg)
  .msg_once_list[[list_item]] <- TRUE
  invisible(NULL)
}

warn_deprecated_once <- function(id, text) {
  if (isTRUE(.msg_once_list[[id]])) {
    return(invisible(NULL))
  }
  age_warn(text)
  .msg_once_list[[id]] <- TRUE
  invisible(NULL)
}
