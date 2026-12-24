FROM oven/bun:1.4 AS build
WORKDIR /app
ENV DATABASE_URL=postgres://build:build@localhost:5432/build ORIGIN=http://localhost:3000 BETTER_AUTH_SECRET=build-only-secret-at-least-32-characters
COPY package.json bun.lock ./
RUN bun install --frozen-lockfile
COPY . .
RUN bun run build

FROM oven/bun:1.4-slim AS runtime
WORKDIR /app
ENV NODE_ENV=production HOST=0.0.0.0 PORT=3000
COPY --from=build /app/package.json /app/bun.lock ./
COPY --from=build /app/node_modules ./node_modules
COPY --from=build /app/build ./build
COPY --from=build /app/drizzle ./drizzle
COPY --from=build /app/scripts ./scripts
COPY --from=build /app/src ./src
COPY --from=build /app/drizzle.config.ts /app/tsconfig.json ./
EXPOSE 3000
CMD ["sh", "-c", "bun run db:migrate && bun run db:seed && bun ./build"]
