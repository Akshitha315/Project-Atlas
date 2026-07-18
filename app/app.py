from flask import Flask

app = Flask(__name__)

@app.route("/")
def home():
    return """
    <!DOCTYPE html>
    <html>
    <head>
        <title>Project Atlas</title>
        <style>
            body{
                font-family:Arial;
                background:#f4f6f8;
                text-align:center;
                margin-top:70px;
            }
            .card{
                width:700px;
                margin:auto;
                background:white;
                padding:30px;
                border-radius:10px;
                box-shadow:0px 0px 10px #ddd;
            }
            h1{
                color:#ff9900;
            }
            h2{
                color:#232f3e;
            }
            p{
                font-size:18px;
            }
        </style>
    </head>

    <body>

    <div class="card">

    <h1>🚀 Project Atlas</h1>

    <h2>Legacy Application Successfully Migrated to AWS</h2>

    <hr>

    <p>Migration Strategy : <b>Rehost (Lift-and-Shift)</b></p>

    <p>AWS Infrastructure : Terraform</p>

    <p>Deployment : Jenkins CI/CD</p>

    <p>Containerization : Docker</p>

    <p>Cloud Platform : AWS</p>

    <p>Status : ✅ Migration Successful</p>

    </div>

    </body>

    </html>
    """

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5001)