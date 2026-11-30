return {
    opts = {
        default = {
            dir_path = "assets",
            file_name = "%Y-%m-%d-%H-%M-%S",
            url_encode_path = false,
            use_absolute_path = false,
            relative_to_current_file = false,
            prompt_for_file_name = true,
            show_dir_path_in_prompt = false,
            use_cursor_in_template = true,
            insert_mode_after_paste = true,
            max_base64_size = 10,
            template = "$FILE_PATH",
            download_images = true,
            drag_and_drop = { enabled = true, insert_mode = false },
        },
        markdown = {
            url_encode_path = true,
            template = "![$CURSOR]($FILE_PATH)",
        },
        tex = {
            template = [[
\begin{figure}[h]
  \centering
  \includegraphics[width=0.8\textwidth]{$FILE_PATH}
  \caption{$CURSOR}
  \label{fig:$LABEL}
\end{figure}
]],
        },
    },
}
