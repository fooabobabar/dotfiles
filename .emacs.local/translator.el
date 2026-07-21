;;; translator.el --- Translation using Codex -*- lexical-binding: t; -*-

;;; Commentary:
;; Translate selected text using Codex CLI.

;;; Code:

;; Name used before the package was renamed from eloqu.
(define-obsolete-variable-alias 'eloqu-translate-prompt
  'translator-translate-prompt "2.0")

(defvar translator-translate-prompt
  (concat
   "Translate the provided text from American English (en-US) "
   "to Brazilian Portuguese (pt-BR). "
   "Preserve the original meaning, tone, context, and technical terminology. "
   "Preserve existing Markdown formatting. "
   "If the input contains web content, HTML, or visually structured text, "
   "convert its structure into clean, well-organized Markdown suitable for saving as a .md file. "
   "Use appropriate headings (#, ##, ###), lists, tables, links, and code blocks. "
   "Preserve URLs, code, commands, filenames, and technical identifiers without translation. "
   "Remove irrelevant web elements such as navigation menus, advertisements, and UI clutter. "
   "Do not summarize, omit, or add meaningful content. "
   "Return only the translated Markdown content, without explanations or surrounding code fences.")
  "Instructions used by Codex for translation and Markdown formatting.")

(defun translator-translate-region (beg end)
  "Translate the selected region between BEG and END using Codex CLI."
  (interactive "r")
  (unless (use-region-p)
    (user-error "Select a region first"))
  (unless (executable-find "codex")
    (user-error "Codex CLI executable not found"))

  (let* ((source (buffer-substring-no-properties beg end))
         (output (generate-new-buffer "*Translation*"))
         (errors (generate-new-buffer " *Translator Errors*"))
         (default-directory temporary-file-directory)
         (process
          (make-process
           :name "translator-translate"
           :buffer output
           :stderr errors
           :command
           (list "codex" "exec"
                 "--sandbox" "read-only"
                 "--skip-git-repo-check"
                 "--ephemeral"
                 translator-translate-prompt)
           :coding 'utf-8
           :connection-type 'pipe
           :noquery t
           :sentinel
           (lambda (proc _event)
             (when (memq (process-status proc) '(exit signal))
               (let ((success
                      (and (eq (process-status proc) 'exit)
                           (zerop (process-exit-status proc)))))
                 (if success
                     (progn
                       (when (buffer-live-p output)
                         (with-current-buffer output
                           (goto-char (point-min))
                           (text-mode)))
                       (when (buffer-live-p errors)
                         (kill-buffer errors))
                       (message "Translation completed"))
                   (message "Translation failed; check errors")
                   (when (buffer-live-p errors)
                     (display-buffer errors)))
                 (when (and success (buffer-live-p output))
                   (display-buffer output))))))))

    (process-send-string process source)
    (process-send-eof process)
    (message "Translating...")))

;; Name used before the package was renamed from eloqu.
(define-obsolete-function-alias 'eloqu-translate-region
  #'translator-translate-region "2.0")

(provide 'translator)

;;; translator.el ends here
