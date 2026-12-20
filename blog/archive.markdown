---
layout: default
title: Blog archive
seo_title: Pete Johns blog archive, every post by year
permalink: /blog/archive/
description: Every blog post on johnsy.com listed by year, from the first entries in 2000 to the latest on software, parkrun, running and life.
---

{% assign posts_by_year = site.posts | where_exp: "post", "post.noindex != true" | group_by_exp: "post", "post.date | date: '%Y'" %}

{% for year in posts_by_year %}

## {{ year.name }}

<ul>
  {% for post in year.items %}
  <li><a href="{{ post.url }}">{{ post.title | escape }}</a></li>
  {% endfor %}
</ul>
{% endfor %}
