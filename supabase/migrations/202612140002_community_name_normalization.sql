-- Normalize common Latin lookalikes, including slashed O.
create or replace function community.safe_name(value text) returns text
language sql immutable strict set search_path = '' as $$
  select case when char_length(btrim(value)) between 2 and 40
    and btrim(value) collate "C" ~ '^[A-Za-zÀÁÂÃÄÅÇÈÉÊËÌÍÎÏÑÒÓÔÕÖØÙÚÛÜÝàáâãäåçèéêëìíîïñòóôõöøùúûüýÿŸ]+([ -][A-Za-zÀÁÂÃÄÅÇÈÉÊËÌÍÎÏÑÒÓÔÕÖØÙÚÛÜÝàáâãäåçèéêëìíîïñòóôõöøùúûüýÿŸ]+)*$'
    and translate(lower(btrim(value)), 'áàâãäåéèêëíìîïóòôõöøúùûüçñýÿ -',
      'aaaaaaeeeeiiiioooooouuuucnyy') !~
        '(https?|www|pontocom|pontonet|discord|telegram|whats(app)?|onlyfans|porn|sexo|sexual|sexshop|nudes?|xxx|estupro|pedofil|nazis|hitler|racist|macaco|viado|bicha|faggot|nigger|retardad|traveco|puta|putaria|piranha|arrombado|caralho|fodase|foder|filhodaputa|buceta|boceta|merda|cuzao|cuzin|fuck|bitch|whore|slut|shit|suast|mata(te|se)|kill(yourself|all))'
    then btrim(value) end
$$;
