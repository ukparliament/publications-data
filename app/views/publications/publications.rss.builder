xml.rss(version: '2.0', 'xmlns:atom': 'http://www.w3.org/2005/Atom' ) do
	xml.channel do
		xml.title           'Research briefings'
		xml.description     @rss_description
		xml.link            @rss_url
		xml.copyright       'https://www.parliament.uk/site-information/copyright-parliament/open-parliament-licence/'
		xml.language        'en-uk'
		xml.managingEditor  'somervillea@parliament.uk (Anya Somerville)'
		xml.pubDate         @publications.any? ? Date.parse(@publications.first.published_at).rfc822 : Date.today.rfc822
		xml.tag!('atom:link', { href: @rss_url, rel: 'self', type: 'application/rss+xml' })
		xml <<              render( partial: 'publications/publication', collection: @publications )
	end
end
