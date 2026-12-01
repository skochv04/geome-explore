const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers':
    'authorization, x-client-info, apikey, content-type',
};

function json(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, 'Content-Type': 'application/json' },
  });
}

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  try {
    const { query, city } = await req.json();
    const text = String(query ?? '').trim();
    if (!text) return json({ places: [] });

    const key = Deno.env.get('GOOGLE_PLACES_API_KEY');
    if (!key) return json({ error: 'Google Places is not configured.' }, 500);

    const response = await fetch(
      'https://places.googleapis.com/v1/places:searchText',
      {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'X-Goog-Api-Key': key,
          'X-Goog-FieldMask':
            'places.id,places.displayName,places.formattedAddress,places.location',
        },
        body: JSON.stringify({
          textQuery: city ? `${text}, ${city}` : text,
          languageCode: 'en',
          pageSize: 8,
        }),
      },
    );
    const data = await response.json();
    if (!response.ok) {
      return json(
        { error: data?.error?.message ?? 'Google Places request failed.' },
        502,
      );
    }

    const places = (data.places ?? [])
      .map((place: Record<string, any>) => ({
        google_place_id: place.id,
        name: place.displayName?.text ?? '',
        address: place.formattedAddress ?? null,
        latitude: place.location?.latitude ?? null,
        longitude: place.location?.longitude ?? null,
      }))
      .filter((place: { name: string }) => place.name.trim() !== '');

    return json({ places });
  } catch (error) {
    return json({ error: String(error) }, 400);
  }
});
