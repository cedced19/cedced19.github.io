# cedced19.github.io

Hi! Here is the source code of my website! It uses [jekyllrb](https://jekyllrb.com/).

The sources are in the `jekyll` branch. The `master` branch only has the built site, published by GitHub Pages.

## Develop

Only [Docker](https://www.docker.com/) is needed:

```sh
docker compose up
```

Then open <http://localhost:4000> (or <http://localhost:4000/fr/>). The pages reload when a file is saved. After a change in `_config.yml`, run `docker compose restart`.

After a change in `Gemfile.lock` or `package-lock.json`, run `docker compose up --build`.

## Publish

Stop `docker compose up` first, it writes in `_site` too. Then build in Docker, and push from the host, which has Node, Git and the SSH key:

```sh
docker compose run --rm website npm run build
npm ci
npm run direct-publish
```

`npm ci` is only needed the first time.
