#!/bin/bash
# Fix all basedata addOrUpdate templates to use onclick

fix_form() {
  local tmpl=$1 url=$2 table=$3
  [ ! -f "$tmpl" ] && return
  # Read URL and table name context from existing template
  local current_url=$(grep -o "url:'[^']*add-or-update'" "$tmpl" | head -1 | sed "s/url:'//;s/'//")
  [ -z "$current_url" ] && current_url="$url"
  
  # Replace submit handler with onclick
  sed -i 's/lay-submit//g' "$tmpl"
  sed -i 's/type="submit"/type="button"/g' "$tmpl" 2>/dev/null
  
  # Replace the AJAX form submit handler with a standalone function
  # Pattern: form.on('submit(...)', function(data) { $.ajax/post({...}) });
  # Replace with: window.doSave = function() { var data = $('#js-form').serialize(); ... }
  
  if grep -q "form\.on.*submit" "$tmpl"; then
    sed -i "s|form\.on('submit([^)]*)',\s*function\s*(\s*\w*\s*)\s*{|window.doSave=function(){var f=\$('#js-form');var data={};f.find('input,select,textarea').each(function(){var n=\$(this).attr('name');if(n)data[n]=\$(this).val();});|" "$tmpl"
    # Replace success handler to close layer
    sed -i "s|layer\.msg('保存成功'[^)]*);|layer.msg('保存成功',{icon:1});parent.layui.table.reload('$table');var i=parent.layer.getFrameIndex(window.name);parent.layer.close(i);|g" "$tmpl"
    # Replace return false; }); at end
    sed -i "s|return false;\s*});|return false;};|g" "$tmpl"
  fi
  echo "Fixed: $tmpl"
}

for f in src/main/resources/templates/basedata/*/addOrUpdate.ftl; do
  fix_form "$f" "" "js-record-table"
done
