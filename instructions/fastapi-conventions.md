# FastAPI Conventions and Patterns

## Project Structure

Organize FastAPI projects with a clear separation between routing, business logic, and data access:

```
src/myapp/
    main.py              # Application factory and startup
    config.py            # Settings via pydantic-settings
    dependencies.py      # Shared dependency providers
    routers/
        __init__.py
        users.py         # User endpoints
        orders.py        # Order endpoints
    services/
        user_service.py  # Business logic
        order_service.py
    models/
        user.py          # SQLAlchemy / ORM models
        order.py
    schemas/
        user.py          # Pydantic request/response schemas
        order.py
    repositories/
        user_repo.py     # Data access layer
        order_repo.py
```

Never put business logic in router functions. Routers handle HTTP concerns (parsing requests, returning responses, status codes). Services contain business rules. Repositories handle database queries.

## Application Factory

Create the FastAPI app in a factory function for testability:

```python
def create_app() -> FastAPI:
    app = FastAPI(title="My API", version="1.0.0")
    app.include_router(users.router, prefix="/api/v1/users", tags=["users"])
    app.include_router(orders.router, prefix="/api/v1/orders", tags=["orders"])
    return app
```

Use lifespan context managers for startup and shutdown logic (database connections, caches):

```python
@asynccontextmanager
async def lifespan(app: FastAPI) -> AsyncGenerator[None, None]:
    await database.connect()
    yield
    await database.disconnect()
```

## Pydantic Schemas

Define separate schemas for creation, update, and response:

```python
class UserCreate(BaseModel):
    email: EmailStr
    name: str = Field(min_length=1, max_length=100)

class UserUpdate(BaseModel):
    name: str | None = None
    email: EmailStr | None = None

class UserResponse(BaseModel):
    id: int
    email: str
    name: str
    created_at: datetime

    model_config = ConfigDict(from_attributes=True)
```

Never expose ORM models directly in API responses. Always use a response schema to control which fields are returned. Use `model_config = ConfigDict(from_attributes=True)` to enable conversion from ORM objects.

## Dependency Injection

Use FastAPI's `Depends()` for injecting services, database sessions, and authentication:

```python
async def get_db() -> AsyncGenerator[AsyncSession, None]:
    async with async_session_factory() as session:
        yield session

async def get_user_service(db: AsyncSession = Depends(get_db)) -> UserService:
    return UserService(db)

@router.get("/{user_id}", response_model=UserResponse)
async def get_user(
    user_id: int,
    service: UserService = Depends(get_user_service),
) -> UserResponse:
    return await service.get_by_id(user_id)
```

Chain dependencies to build a dependency graph. Keep each dependency focused on a single responsibility.

## Error Handling

Define custom exception classes and register exception handlers:

```python
class NotFoundError(Exception):
    def __init__(self, resource: str, resource_id: str | int) -> None:
        self.resource = resource
        self.resource_id = resource_id

@app.exception_handler(NotFoundError)
async def not_found_handler(request: Request, exc: NotFoundError) -> JSONResponse:
    return JSONResponse(
        status_code=404,
        content={"detail": f"{exc.resource} {exc.resource_id} not found"},
    )
```

Never return stack traces or internal error details to clients. Log the full error server-side and return a generic message with an appropriate HTTP status code.

Use `HTTPException` for simple cases. Use custom exception handlers when you need consistent error formatting across the application.

## Authentication and Authorization

Use dependency-based authentication. Define a `get_current_user` dependency that validates tokens and returns the authenticated user:

```python
async def get_current_user(
    token: str = Depends(oauth2_scheme),
    db: AsyncSession = Depends(get_db),
) -> User:
    payload = verify_token(token)
    user = await db.get(User, payload.sub)
    if user is None:
        raise HTTPException(status_code=401, detail="Invalid credentials")
    return user
```

For role-based access, create dependency factories:

```python
def require_role(role: str) -> Callable:
    async def check_role(user: User = Depends(get_current_user)) -> User:
        if role not in user.roles:
            raise HTTPException(status_code=403, detail="Insufficient permissions")
        return user
    return check_role
```

## API Versioning

Prefix all routes with `/api/v1/`. When introducing breaking changes, create a new version (`/api/v2/`) while maintaining the previous version during a deprecation period.

## Response Patterns

Use appropriate HTTP status codes:

- 200 for successful GET, PUT, PATCH
- 201 for successful POST that creates a resource
- 204 for successful DELETE with no response body
- 400 for validation errors
- 401 for authentication failures
- 403 for authorization failures
- 404 for missing resources
- 422 is returned automatically by FastAPI for request validation errors

For list endpoints, support pagination:

```python
@router.get("/", response_model=list[UserResponse])
async def list_users(
    skip: int = Query(0, ge=0),
    limit: int = Query(20, ge=1, le=100),
    service: UserService = Depends(get_user_service),
) -> list[UserResponse]:
    return await service.list(skip=skip, limit=limit)
```

## Testing FastAPI

Use `httpx.AsyncClient` with `app.router` for async test clients:

```python
@pytest.fixture
async def client(app: FastAPI) -> AsyncGenerator[AsyncClient, None]:
    async with AsyncClient(transport=ASGITransport(app=app), base_url="http://test") as ac:
        yield ac

async def test_get_user(client: AsyncClient) -> None:
    response = await client.get("/api/v1/users/1")
    assert response.status_code == 200
```

Override dependencies in tests to inject mocks or test databases.
