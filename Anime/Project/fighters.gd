extends RefCounted
const names=["Сэй","Рэйна","Тору","Аса","Кэй","Суми"]
const looks=[
 [0,6,0,5,0,0,4,2,0,0,0,3,4,0],
 [0,5,0,5,0,0,4,0,0,0,0,0,4,0],
 [2,0,1,1,0,2,4,2,0,0,2,2,1,1],
 [0,4,0,4,0,0,3,2,1,0,0,0,4,0],
 [0,3,2,3,1,1,1,0,2,0,2,0,2,1],
 [0,2,1,3,3,1,3,2,1,0,0,4,1,0]]
const kits=[[2,7],[3,5],[0,8],[4,9],[1,6],[3,9]]
const stage=Vector3(0,0,90)
const shades=["1f97ae","c4422c","756645","7654b1","377872","ba4874"]
const images=[preload("res://faces/p0.png"),preload("res://faces/p1.png"),preload("res://faces/p2.png"),preload("res://faces/p3.png"),preload("res://faces/p4.png"),preload("res://faces/p5.png")]
static func portrait(id):
 return images[id]
