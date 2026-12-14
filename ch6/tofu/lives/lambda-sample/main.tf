provider "aws" {
  region = "${var.region}"
}

module "function" {
  source  = "../../modules/lambda"
  name        = "${var.name}-${var.environment}"     
  src_dir     = "${path.module}/src" 
  runtime     = "nodejs22.x"         
  handler     = "index.handler"      
  memory_size = var.memory_size                  
  timeout     = 5                    


  environment_variables = {          
    NODE_ENV = "dev"
  }

  create_url = true

}