import test from 'node:test';import assert from 'node:assert/strict';import {xyz,tree,nearest,km,chord,parseCSV,contains,sampleDistrict} from './geo.mjs';
test('CSV quoted comma and CRLF',()=>assert.deepEqual(parseCSV('x,"a,b",z\r\n1,"q""w",3'),[['x','a,b','z'],['1','q"w','3']]));
test('spherical distance at equator 1 degree',()=>assert.ok(Math.abs(km(chord(xyz(0,0),xyz(1,0)))-111.195)<.01));
test('KD-tree exact vs brute force',()=>{let pts=Array.from({length:130},(_,i)=>({id:i,v:xyz(125+(i*1.3)%6,33+(i*2.1)%5)}));let t=tree(pts.slice());for(let i=0;i<50;i++){let q=xyz(125+(i*.77)%6,33+(i*.43)%5);let d=Math.min(...pts.map(p=>chord(q,p.v)));assert.ok(Math.abs(nearest(t,q).distance-km(d))<1e-8)}});
test('point-in-polygon excludes holes',()=>{let p=[[[[0,0],[3,0],[3,3],[0,3],[0,0]],[[1,1],[2,1],[2,2],[1,2],[1,1]]]];assert.equal(contains([1.5,1.5],p),false);assert.equal(contains([.5,.5],p),true)});
test('small district falls back to interior representative',()=>{let p=[[[[127,37],[127.0002,37],[127.0002,37.0002],[127,37.0002],[127,37]]]];let r=sampleDistrict(p);assert.ok(r.pts.length>=1);assert.ok(r.pts.every(x=>contains(x,p)))});

