provider "aws" {
  region = "ap-southeast-2"
}

module "function" {
  source  = "../../modules/lambda"
  name        = var.name      
  src_dir     = "${path.module}/src" 
  runtime     = "nodejs22.x"         
  handler     = "index.handler"      
  memory_size = 128                  
  timeout     = 5                    


  environment_variables = {          
    NODE_ENV = "dev"
  }

  create_url = true

}