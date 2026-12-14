terraform {
  backend "local" {
    path = ".${var.name}.tfstate"
  }
}