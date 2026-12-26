# Dev environment only: the site itself is static and hosted by GitHub Pages.
# The sources are not copied in the image, docker-compose.yml mounts them.

# Node: `minify`, and `uglifier` (a Ruby gem) needs a JavaScript runtime
FROM node:22-bullseye-slim AS node
WORKDIR /srv
COPY package.json package-lock.json ./
RUN npm ci --no-audit --no-fund

# Ruby 2.7 is the version matching the gems of Gemfile.lock (2020)
# The full image has the compilers for the native gems. No apt-get on purpose:
# Debian bullseye is end of life and its packages are leaving the mirrors.
FROM ruby:2.7-bullseye AS gems
WORKDIR /srv/site
COPY Gemfile Gemfile.lock ./
RUN bundle config set --global frozen true \
 && bundle install --jobs "$(nproc)" --retry 3

FROM ruby:2.7-slim-bullseye
ENV LANG=C.UTF-8
COPY --from=node /usr/local/bin/node /usr/local/bin/node
COPY --from=node /usr/local/lib/node_modules/npm /usr/local/lib/node_modules/npm
RUN ln -s ../lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm \
 && ln -s ../lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx
# One level above the sources: found by npm and node, but not hidden by the mount
COPY --from=node /srv/node_modules /srv/node_modules
COPY --from=gems /usr/local/bundle /usr/local/bundle
WORKDIR /srv/site
EXPOSE 4000 35729
