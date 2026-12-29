# TODO: comment form

Posts have a "Send me a comment by email" link for now. When there are more than a
few comments, switch to the form:

1. Deploy `comments.gs` (the steps are at the top of that file).
2. Add `comment_form_url: "https://script.google.com/macros/s/.../exec"` to `_config.yml`.
3. Send one real comment. The script has only been tested with a stand-in for Google's mail service.
