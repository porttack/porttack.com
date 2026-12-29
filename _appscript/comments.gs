/**
 * Comment form for porttack.com. The form on a post sends here, and this emails it
 * to whoever owns the script. Nothing is stored and nothing is posted on its own.
 *
 * Set up, once:
 *   1. script.google.com, New project, paste this file over Code.gs.
 *   2. Deploy > New deployment > Web app. Execute as: Me. Who has access: Anyone.
 *   3. Approve the permission to send email as you.
 *   4. Put the /exec address in _config.yml:  comment_form_url: "https://script.google.com/macros/s/.../exec"
 * After changing this file: Deploy > Manage deployments > edit > New version.
 */
function doPost(e) {
  var p = (e && e.parameter) || {};
  if (p.website) return reply(true);   // hidden field: only a bot fills it in

  var name = clean(p.name, 60).replace(/\s+/g, ' ');
  var email = clean(p.email, 100);
  var text = clean(p.comment, 3000);
  var slug = clean(p.slug, 100).replace(/[^a-z0-9-]/gi, '');
  if (!name || !text || !slug) return reply(false);

  var today = Utilities.formatDate(new Date(), 'America/Los_Angeles', 'yyyy-MM-dd');
  var message = {
    to: Session.getEffectiveUser().getEmail(),
    subject: 'porttack.com comment from ' + name + ' on ' + slug,
    body: [
      'From: ' + name + (email ? ' <' + email + '>' : ''),
      'Post: https://porttack.com' + clean(p.page, 200).replace(/\s/g, ''),
      '',
      text,
      '',
      '---',
      'To show it on the post, add these lines to _data/comments/' + slug + '.yml and push:',
      '',
      '- name: ' + JSON.stringify(name),
      '  date: ' + today,
      '  text: ' + JSON.stringify(text)
    ].join('\n')
  };
  if (/^[^\s@,;<>]+@[^\s@,;<>]+\.[^\s@,;<>]+$/.test(email)) message.replyTo = email;
  MailApp.sendEmail(message);
  return reply(true);
}

function clean(value, max) {
  return String(value || '').replace(/\r\n?/g, '\n').trim().slice(0, max);
}

function reply(ok) {
  return ContentService.createTextOutput(JSON.stringify({ ok: ok }))
    .setMimeType(ContentService.MimeType.JSON);
}
