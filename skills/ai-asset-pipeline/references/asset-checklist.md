# Asset manifest and delivery checklist

```yaml
name: hero-video
role: "hero background"
source: supplied | generated | licensed-stock | placeholder
provider: null
prompt_or_reference: ""
license_or_provenance: ""
dimensions: ""
duration: null
poster: ""
derivatives: []
alt_or_transcript: ""
fallback: ""
max_bytes: null
review_status: draft | approved | rejected
```

Before shipping, verify source provenance, crop behavior, modern derivatives, poster frame, captions or transcript where needed, lazy-loading, caching, reduced-motion behavior, and a non-media fallback. Keep large source files outside git unless the repository explicitly owns them.
