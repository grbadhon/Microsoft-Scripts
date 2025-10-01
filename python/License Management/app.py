"""
FastAPI application for License Management POC
"""
from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles
from fastapi.responses import FileResponse, JSONResponse, HTMLResponse
from pathlib import Path
from graph_client import GraphAPIClient
from analyzer import LicenseAnalyzer
from auth_manager import AuthManager

app = FastAPI(title="M365 License Management POC")

# Configure CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["GET", "POST", "OPTIONS"],
    allow_headers=["*"],
    expose_headers=["*"]
)

# Mount static files
static_dir = Path("static")
if not static_dir.exists():
    static_dir.mkdir(parents=True)
app.mount("/static", StaticFiles(directory=str(static_dir)), name="static")

@app.get("/", response_class=HTMLResponse)
async def read_root():
    return FileResponse("static/index.html")

@app.get("/health")
async def health_check():
    """Health check endpoint"""
    return {"status": "healthy"}

# Initialize clients lazily when needed
graph_client = None
auth_manager = AuthManager()

def get_graph_client():
    global graph_client
    if graph_client is None:
        graph_client = GraphAPIClient()
    return graph_client

license_analyzer = None

def get_license_analyzer():
    global license_analyzer
    if license_analyzer is None:
        license_analyzer = LicenseAnalyzer(get_graph_client())
    return license_analyzer

@app.get("/auth/init")
async def init_auth():
    """Initialize authentication process"""
    try:
        # Clear any existing authentication
        auth_manager._credential = None
        auth_manager._client = None
        auth_manager._auth_info = None
        
        # Start new authentication
        print("Debug - Starting authentication")
        auth_manager.authenticate()
        print("Debug - Authentication completed")
        
        # Try a test call to verify authentication
        client = get_graph_client()
        test_response = client.get_licenses()
        
        if test_response is None:
            raise Exception("Failed to retrieve licenses during authentication test")
        
        print(f"Debug - Test response: Retrieved {len(test_response)} licenses")
        
        return JSONResponse({
            "status": "success",
            "message": "Authentication successful"
        })
    except Exception as e:
        import traceback
        print(f"Debug - Authentication error in /auth/init: {str(e)}")
        print(f"Debug - Traceback: {traceback.format_exc()}")
        raise HTTPException(
            status_code=500,
            detail=f"Authentication initialization failed: {str(e)}"
        )

@app.get("/auth/status")
async def auth_status():
    """Check authentication status"""
    try:
        client = auth_manager.get_graph_client()
        # Test the client by making a simple Graph API call
        if client:
            try:
                # Try to access /me endpoint to verify authentication
                me = client.users.get_me()
                return JSONResponse({"authenticated": True})
            except Exception:
                return JSONResponse({"authenticated": False})
        return JSONResponse({"authenticated": False})
    except Exception as e:
        return JSONResponse({
            "authenticated": False,
            "error": str(e)
        })

@app.get("/licenses")
async def get_licenses():
    """Get all license subscriptions"""
    try:
        client = get_graph_client()
        licenses = client.get_licenses()
        if licenses is None:
            raise HTTPException(
                status_code=500,
                detail="Failed to retrieve licenses"
            )
        return licenses.to_dict('records')
    except Exception as e:
        raise HTTPException(
            status_code=500,
            detail=f"Failed to get licenses: {str(e)}"
        )

@app.get("/users")
async def get_users():
    """Get all users with their license assignments"""
    try:
        client = get_graph_client()
        users = client.get_users_with_licenses()
        if users is None:
            raise HTTPException(
                status_code=500,
                detail="Failed to retrieve users"
            )
        return users.to_dict('records')
    except Exception as e:
        raise HTTPException(
            status_code=500,
            detail=f"Failed to get users: {str(e)}"
        )

@app.get("/analysis")
async def get_analysis():
    """Get license usage analysis"""
    try:
        analyzer = get_license_analyzer()
        analyzer.load_data()
        usage_data = analyzer.analyze_usage()
        return usage_data.to_dict('records')
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@app.get("/recommendations")
async def get_recommendations():
    """Get license optimization recommendations"""
    try:
        analyzer = get_license_analyzer()
        recommendations = analyzer.generate_recommendations()
        return recommendations
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
